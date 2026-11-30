
$TimeStamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Write-Output ("Begin Pre-Install [$TimeStamp]`n" + "=" * 39 + "`n")

########################################################################

# Get Config from file
Function GetConfig {
	Param (
		[Parameter(Mandatory = $True)] [string]$FilePath
	)

	Return Get-Content "$FilePath" | Where-Object { $_ -Match '=' } | ForEach-Object { $_ -Replace "#.*", "" } | ForEach-Object { $_ -Replace "\\", "\\" } | ConvertFrom-StringData
}

# Transform string to a version object
Function ToVersion {
	Param (
		[Parameter(Mandatory = $true)] [string]$Version
	)

	$Version = $Version -Replace '[^\d\.].*$', ''
	$Version = "$Version.0.0.0"
	$Version = $Version -Replace '\.+',     '.'
	$Version = $Version -Replace '\.0+',    '.0'
	$Version = $Version -Replace '\.0(\d)', '.$1'
	$Version = $Version.Split('.')[0,1,2,3] -Join '.'
	Return [version]$Version
}

# Run MSI or EXE with timeout control
Function Run-Exec {
	Param (
		[Parameter(Mandatory = $True)] [string]$Name,
		[Parameter(Mandatory = $True)] [string]$FilePath,
		[Parameter(Mandatory = $True)] [string]$ArgumentList,
		[Parameter(Mandatory = $False)] [int]$Timeout = 300
	)

	$Proc = Start-Process -FilePath "$FilePath" -ArgumentList "$ArgumentList" -WindowStyle 'Hidden' -ErrorAction 'SilentlyContinue' -PassThru

	$Timeouted = $Null # Reset any previously set timeout
	# Wait up to 180 seconds for normal termination
	$Proc | Wait-Process -Timeout $Timeout -ErrorAction SilentlyContinue -ErrorVariable Timeouted
	If ($Timeouted) {
		# Terminate the process
		$Proc | Kill
		Write-Output "Error: kill $Name uninstall exe"
		Return
	} ElseIf ($Proc.ExitCode -ne 0) {
		Write-Output "Error: $Name uninstall return code $($Proc.ExitCode)"
		Return
	}
}

########################################################################

$UninstallKeys = @(
	'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
	'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
)

########################################################################

# Get Config: Version
#$Config = GetConfig -FilePath 'winsoft-config.ini'
#$RefVersion = ToVersion $Config.Version
#$RefName = $Config.RegexSearch
#Write-Output "Config:`n * Version: $RefVersion`n * RegexSearch: $RefName"

########################################################################
# Put your specific code here

Function Install-WindowsUpdates {
	[CmdletBinding()]
	param()

	$ErrorActionPreference = 'Stop'

	Try {
		Write-Host '[INFO] Initializing Windows Update session...'
		$Session = New-Object -ComObject Microsoft.Update.Session
		$Session.ClientApplicationID = 'Custom Windows Update Script'
		$Searcher = $Session.CreateUpdateSearcher()

		Write-Host '[INFO] Searching for available updates...'
		# Search for software updates and drivers
		$SearchResult = $Searcher.Search(
			'IsInstalled=0 and IsHidden=0'
		)
		If ($SearchResult.ResultCode -ne 2) {
			Write-Host "[ERROR] Windows Update search failed. ResultCode: $($SearchResult.ResultCode)"
			Return 21
		}

		$Updates = New-Object -ComObject Microsoft.Update.UpdateColl
		ForEach ($Update in $SearchResult.Updates) {
			$Type = If ($Update.Type -eq 1) { 'Software' } Else { 'Driver' }
			Write-Host "[INFO] Update found [$Type]: $($Update.Title)"
			#if ($Update.InstallationBehavior.CanRequestUserInput) {
			#	Write-Host "[WARNING] Skipping update requiring user interaction: $($Update.Title)"
			#	continue
			#}
			If (-not $Update.EulaAccepted) {
				Write-Host "[INFO] Accepting EULA: $($Update.Title)"
				$Update.AcceptEula()
			}
			[void]$Updates.Add($Update)
		}

		If ($Updates.Count -eq 0) {
			Write-Host '[INFO] No applicable updates found.'
			Return 0
		}
		Write-Host "[INFO] $($Updates.Count) update(s) found."
		# Download updates
		Write-Host '[INFO] Starting update download...'
		$Downloader = $Session.CreateUpdateDownloader()
		$Downloader.Updates = $Updates
		$DownloadResult = $Downloader.Download()
		Write-Host "[INFO] Download operation completed. ResultCode: $($DownloadResult.ResultCode)"

		If ($DownloadResult.ResultCode -notin 2, 3) {
			Write-Host "[ERROR] Update download failed. ResultCode: $($DownloadResult.ResultCode)"
			Return 22
		}
		# Build a collection containing successfully downloaded updates
		$DownloadedUpdates = New-Object -ComObject Microsoft.Update.UpdateColl

		For ($CurrentItem = 0; $CurrentItem -lt $Updates.Count; $CurrentItem++) {
			$Update = $Updates.Item($CurrentItem)
			$Result = $DownloadResult.GetUpdateResult($CurrentItem)

			If ($Update.IsDownloaded) {
				[void]$DownloadedUpdates.Add($Update)
				Write-Host "[INFO] Download completed: $($Update.Title)"
			} Else {
				Write-Host "[WARNING] Update not downloaded: $($Update.Title) - ResultCode: $($Result.ResultCode)"
			}
		}

		If ($DownloadedUpdates.Count -eq 0) {
			Write-Host '[WARNING] No updates are ready for installation.'
			Return 22
		}

		# Install updates
		Write-Host "[INFO] Installing $($DownloadedUpdates.Count) update(s)..."
		$Installer = $Session.CreateUpdateInstaller()
		$Installer.Updates = $DownloadedUpdates
		$InstallResult = $Installer.Install()
		Write-Host "[INFO] Installation operation completed. ResultCode: $($InstallResult.ResultCode)"

		# Display individual installation results
		$FailedUpdates = 0
		For ($CurrentItem = 0; $CurrentItem -lt $DownloadedUpdates.Count; $CurrentItem++) {
			$Update = $DownloadedUpdates.Item($CurrentItem)
			$Result = $InstallResult.GetUpdateResult($CurrentItem)

			If ($Result.ResultCode -eq 2) {
				Write-Host "[SUCCESS] $($Update.Title)"
			} ElseIf ($Result.ResultCode -eq 3) {
				Write-Host "[WARNING] $($Update.Title) - Completed with errors"
				$FailedUpdates++
			} Else {
				Write-Host "[ERROR] $($Update.Title) - ResultCode: $($Result.ResultCode)"
				$FailedUpdates++
			}
		}

		If ($InstallResult.RebootRequired) {
			Write-Host '[WARNING] A system restart is required.'
		} Else {
			Write-Host '[INFO] No system restart is required.'
		}

		If ($FailedUpdates -gt 0) {
			Write-Host "[WARNING] $FailedUpdates update(s) failed or completed with errors."
			Return 23
		}

		Write-Host '[SUCCESS] Windows Update installation completed successfully.'
		Return 10
	}
	Catch {
		Write-Host "[ERROR] $($_.Exception.Message)"
		Return 99
	}
}

# Main execution
$ReturnCode = Install-WindowsUpdates

# Code  Meaning
#  0    No updates
# 10    Installation successful
# 21    Search failed
# 22    Download failed
# 23    One or more installations failed
# 99    Unexpected error

########################################################################

# View
#$ReturnCode = 0
#ForEach ($Key in Get-ChildItem -Recurse $UninstallKeys) {
#	$App = Get-ItemProperty -Path $Key.PSPath
#	If ($App.DisplayName -notmatch $RefName) { Continue }
#
#	$DisplayVersion = ToVersion $App.DisplayVersion
#	$KeyProduct     = $Key.PSChildName
#	Write-Output "Installed: $($App.DisplayName) / $DisplayVersion / $KeyProduct / $($App.UninstallString)"
#}
Write-Output "ReturnCode: $ReturnCode"
Exit $ReturnCode

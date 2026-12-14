
$TimeStamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Write-Output ("`nBegin Post-Install [$TimeStamp]`n" + "=" * 40 + "`n")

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
$Config = GetConfig -FilePath 'winsoft-config.ini'
$RefVersion = ToVersion $Config.Version
$RefName = $Config.RegexSearch
Write-Output "Config:`n * Version: $RefVersion`n * RegexSearch: $RefName"

########################################################################
# Put your specific code here

$SoftName = $Config.Name

$RefUninstallString = ''

# Clean old duplicate key with Stormshield SSL VPN Client in the name (same uninstall string)
ForEach ($Key in Get-ChildItem -Recurse $UninstallKeys) {
	$App = Get-ItemProperty -Path $Key.PSPath
	If ($App.DisplayName -notmatch $RefName) { Continue }

	$DisplayVersion = ToVersion $App.DisplayVersion
	$KeyProduct     = $Key.PSChildName
	$Exe = $App.UninstallString
	Write-Output "Key Item: $Name $DisplayName $DisplayVersion $Exe"
	If ($DisplayVersion -eq $RefVersion) {
		$RefUninstallString = $Exe
		$KeyPath = $App.PSPath
		Write-Output "Ref Key: $DisplayName / $DisplayVersion / $Exe / $KeyPath"
	}
}

If ($RefUninstallString -ne '') {
	ForEach ($Key in Get-ChildItem -Recurse $UninstallKeys) {
		$App = Get-ItemProperty -Path $Key.PSPath
		If ($App.DisplayName -notmatch $RefName) { Continue }

		$DisplayVersion = ToVersion $App.DisplayVersion
		$KeyProduct     = $Key.PSChildName
		$Exe = $App.UninstallString
		Write-Output "Check Key: $($App.DisplayName) : $DisplayVersion < $RefVersion ?"
		If (($Exe -eq $RefUninstallString) -And ($DisplayVersion -lt $RefVersion)) {
			$KeyPath = $App.PSPath
			Write-Output "Remove Key: $($App.DisplayName) / $DisplayVersion / $Exe / $KeyPath"
			Remove-Item -Path "$KeyPath" -Force -Recurse -ErrorAction SilentlyContinue
		}
	}
}

$SoftInstalled = $False
# Test if installed
ForEach ($Key in Get-ChildItem -Recurse $UninstallKeys) {
	$App = Get-ItemProperty -Path $Key.PSPath
	If ($App.DisplayName -notmatch $RefName) { Continue }

	$SoftInstalled = $True
	}
If ($SoftInstalled -eq $False) {
	$Exe = 'MsiExec.exe'
	$Args = '/i "' + "Stormshield-SSL-VPN-Client-$($Config.Version)-fr-FR.msi" + '" /quiet /norestart'
	Write-Output "Install EXE: $Exe $Args"
	Run-Exec -FilePath "$Exe" -ArgumentList "$Args" -Name "$SoftName"
}

# Remove autostart for all users (added by the MSI: HKCU\...\Run "Stormshield SSL VPN Client")
$RunPath = 'Software\Microsoft\Windows\CurrentVersion\Run'
ForEach ($User in Get-ChildItem 'Registry::HKEY_USERS' -ErrorAction SilentlyContinue) {
	$Key = "Registry::$($User.Name)\$RunPath"
	If (Test-Path "$Key") {
		Remove-ItemProperty -Path "$Key" -Name "$SoftName" -ErrorAction SilentlyContinue
		Write-Output "Remove Autostart: $Key\$SoftName"
	}
}

########################################################################

# View
$ReturnCode = 143
ForEach ($Key in Get-ChildItem -Recurse $UninstallKeys) {
	$App = Get-ItemProperty -Path $Key.PSPath
	If ($App.DisplayName -notmatch $RefName) { Continue }

	$DisplayVersion = ToVersion $App.DisplayVersion
	$KeyProduct     = $Key.PSChildName
	Write-Output "Installed: $($App.DisplayName) / $DisplayVersion / $KeyProduct / $($App.UninstallString)"

	If ($DisplayVersion -gt $RefVersion) {
		$ReturnCode = [Math]::Min($ReturnCode, 141)
	} ElseIf ($DisplayVersion -eq $RefVersion) {
		$ReturnCode = 0
	} Else {
		$ReturnCode = [Math]::Min($ReturnCode, 142)
	}
}
Write-Output "ReturnCode: $ReturnCode"
Exit $ReturnCode

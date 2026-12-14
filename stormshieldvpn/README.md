# Stormshield SSL VPN Client - VPN client for Stormshield network security products

Stormshield SSL VPN Client is the VPN client used to securely connect to
Stormshield network security products (SNS firewalls, remote access). It
integrates an OpenVPN engine and installs the required TAP driver.

* Website : https://www.stormshield.com/
* Download : https://vpn.stormshield.eu/download/

The installer is a WiX MSI for x64 which installs into
`C:\Program Files (x86)\Stormshield\SSL VPN Client\` with the main
executable `SSLVPNClient.exe`. It registers a Windows service
`SSLVPNService` (auto start) and a Start Menu entry
`Stormshield\Stormshield SSL VPN Client.lnk`. No desktop shortcut is created.

* Silent install : `MsiExec.exe /i "Stormshield-SSL-VPN-Client-<VERSION>-fr-FR.msi" /quiet /norestart`

The MSI adds an autostart value in `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`
(`"SSLVPNClient.exe" -minimized`); the post-install script removes it for all users.


## Register Key

Example :

 | Hive | DisplayName | Publisher | DisplayVersion | KeyProduct | UninstallExe |
 |:---- |:----------- |:--------- |:-------------- |:---------- |:------------ |
 | HKLM | Stormshield SSL VPN Client | Stormshield | 5.1.3 | `{4893060F-234D-4C7F-8386-8502C5E18CE1}` | `MsiExec.exe /X{4893060F-234D-4C7F-8386-8502C5E18CE1}` |

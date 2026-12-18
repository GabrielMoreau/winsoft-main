# WinSoft-Main - Windows AutoBuild Silent Package Software

WinSoft is the acronym for Windows Software.
`WinSoft-Main` helps you create packages (Zip archives with a built-in silent installer) of the latest versions of many standard Windows software.
A better name could be Windows AutoBuild Silent Package Software.
The main repository contains the most common software packages, and you can (and should) associate it with a conf repository containing the configuration related to your site.
This is only useful for certain packages.

The master Git repository in on the [GRICAD Gitlab](https://gricad-gitlab.univ-grenoble-alpes.fr/legi/soft/trokata/winsoft-main).
Other Git repository are mirror or fork.

`WinSoft-Main` is one of the components of the WinSoft framework.
Two other important components are `WinSoft-Loop` and `WinSoft-Conf`.
See https://gricad-gitlab.univ-grenoble-alpes.fr/legi/soft/trokata/winsoft-loop/-/blob/main/README.md.

## Package structure

Each folder (except the common folder) contains a piece of software (or a coherent set of software) that is useful to users.
In each folder there is a `Makefile` which will build the OCS Inventory package which is just a Zip archive.
Inside this archive, the DOS script `install.bat` starts the installation process, or uninstallation if it is an obsolete software package with `uninstall` in its name.
There are sometimes `pre-install.ps1` and `post-install.ps1` scripts written in PowerShell.

With a little work, it would be quite easy to transform these Zip archives into WAPT, or PDQ Deploy packages.

```bash
make
make ocs
```

You just have to put this Zip package on your server.
The command to run for the installation is always `install.bat`.

## References

There are projects with a similar objective.
This allows you to find installation parameters so that the installation is silent, for example.

Depending on the tool used to create the executable (EXE or MSI), there are a number of standard flags for silent installation.
However, in some cases, no flag will work...

* The [advancedinstaller](https://www.advancedinstaller.com/silent-install-exe-msi-applications.html)
  website provides a list of most flags, depending on the type of tool
  used to create the installer.
* A nice documentation is also on the [Inno Setup](https://jrsoftware.org/ishelp/index.php?topic=setupcmdline) installer.

Here are just a few of these projects or websites with information
that is often relevant:

* [Chocolatey](https://chocolatey.org/) - [wikipedia](https://en.wikipedia.org/wiki/Chocolatey), [github](https://github.com/chocolatey/choco)
* [WAPT](https://www.tranquil.it/) - [wikipedia](https://fr.wikipedia.org/wiki/Wapt_(logiciel))
* [SilentInstallHQ](https://silentinstallhq.com) - [knowledge-base](https://silentinstallhq.com/silent-install-knowledge-base/)
* [Silent-Install.net](https://silent-install.net/)
* [Scoop](https://github.com/ScoopInstaller/Scoop) - [wikipedia](https://en.wikipedia.org/wiki/Scoop_Package_Manager), [non-portable](https://github.com/ScoopInstaller/Nonportable)
* [WPKG](https://wpkg.org/)

There's an up-to-date list of [package managers](https://en.wikipedia.org/wiki/List_of_software_package_management_systems)
on [Wikipedia](https://en.wikipedia.org).

## Master Target

A master `Makefile` at the root of the project allows all packages to
be built automatically. It is possible to put a `.no-auto-update` file in each
folder to avoid this construction.
There are other possible targets. Look at the `Makefile` source.

* `help`               show this help
* `build-all`          build all package except if `.no-auto-update` file
* `clean-all`          clean all package except if `.no-auto-update` file
* `checksum-all`       all package checksum files except if `.no-auto-update` file
* `last-checksum`      package checksum file if version have changed
* `unrealized-updates` try to find packages that are not uptodate
* `list-pkg`           list all package
* `list-version`       list all version package except if `.no-auto-update` file
* `list-md`            list all package in markdown format
* `space`              clean (remove) old package to get disk space
* `version`            get all package version except if `.no-auto-update` file
* `ocs-push`           push last packages (see target last-checksum) on your OCS server except if `.no-ocs-pkgpush` file
* `ocs-push-all`       push all packages that have not yet been pushed, unless the `.no-ocs-pkgpush` file exists.
* `ocs-pretend-pushed` act as if all packages have already been downloaded to the OCS server

The main Makefile also has two variables: `KEEP` (number of software packages to keep, default 2) and
`TIMEWINDOW` (time window in which the version to be changed is taken into account, default 1.25 days).
These two variables can be in the configuration Makefile `../winsoft-conf/_common/main.mk` (see below),
or on the command line during execution.

```bash
make TIMEWINDOW=2 ocs-push
```

## Configuration - WinSoft-Conf

However, some packages need some parameters.
These parameters depend on your site.
So, in addition to the `winsoft-main` folder, you should have a `winsoft-conf` folder.
The `Makefile` will fetch the settings from a file in this folder.
There is an example file in the package in which a setting is needed.

To find out which settings you can customize for your site, the `_common` directory contains a few files that are common to all packages.

* The main file is `conf.mk`.
  It lists the settings along with their default values (which don't always work) and is loaded at the end of the Makefile configuration, just before the first targets
* The `flag.mk` file is loaded at the beginning of the Makefile and allows you, for example, to set the value of the `CURLFLAGS` variable.
  This makes it possible to add options to `curl` if needed.
* The `main.mk` file allows you to set the values of several global variables:
  * `KEEP`: Number of versions of the same package to keep (`KEEP:=1`)
  * `TIMEWINDOW`: Time window for taking into account the latest changes (`TIMEWINDOW:=1.25`)
* The `no-auto-update.conf` file lists the packages to be ignored.
  It has the same effect as placing an empty `.no-auto-update` file in a package’s directory.
  Both have the same effect.
  The solution in `_common` centralizes the process, making version control easier.
  The other method is more flexible at first.

## Package build error code

Here are some error exit code used in `Makefile`:

* Error 11: Version is undefined
* Error 12: Incorrect version or format for the downloaded file
* Error 13: A new version probably exists online
* Error 14: Two uploaded files (binaries) with the same checksum
* Error 15: Same version, but with a different checksum
* Error 16: Return back to an older version

Error codes specific to scripts launched in `Makefile`:

* Error 20-29: Incorrect option parameter
* Error 30-39: Parameter in incorrect format
* Error 40-49: Error in script execution

Error code in `Makefile` specific to OCS Inventory targets:

* Error 50: Zip archive does not exist
* Error 51: Package already uploaded

## Package deploy error code

Not all packages currently handle return codes correctly.
When handled correctly, if the installer returns an error code, it is returned at the end of the installation.
At the same time, the installation script can handle the following error codes itself:

* Error 140: The software has been attempted to be installed MAX_RETRY times and unfortunately, it is still not installed.
* Error 141: The version on the workstation is higher than the version deployed after the installation procedure.
* Error 142: The version on the workstation is lower than the version deployed after the installation procedure.
* Error 143: There is no trace of the software on the workstation after the installation procedure.
* Error 146: The software is already installed in a version equal to or higher than the one before starting the installation procedure.
* Error 147: The software is already installed in a lower version before starting the installation procedure. Normally, the installation script then launches the update.
* Error 148: The software cannot be installed because the version of the operating system (primarily Windows) is not compatible.
* Error 149: The installation program is not in the archive to be deployed!

When uninstalling a package, the script can handle the following error codes:

* Error 150: A version of the software is always installed based on the registry
* Error 151: There is one version remaining, and the version installed on the workstation is newer than the one that is uninstalled at the end of this procedure.
* Error 152: There is still one version remaining, and the version installed on the workstation is older than the one that is uninstalled at the end of this procedure.
* Error 153: The uninstallation process did not work, and the version mentioned above is still on the workstation.

## Extend

`WinSoft-Main` may not contain your software.
You can make suggestions via PR (Pull Request), email, or any other means.
However, you probably have internal software that you don't want to share publicly.
That's perfectly natural.

You can therefore create a local repository with software that will follow the same structure as `winsoft-main`.
You can call it `winsoft-local` or `winsoft-close`, for example.
In order to manage all these repositories with a single `Makefile`, there is the `winsoft-loop` project, which allows you to execute all useful targets from a single folder.

See [winsoft-loop](https://gricad-gitlab.univ-grenoble-alpes.fr/legi/soft/trokata/winsoft-loop).

## How it works

Most of the downloads use the `curl` tool and not `wget`,
this allows to have the scripts running under GNU/Linux and MacOSX environments.
Indeed, the packages are currently all built under these environments
to facilitate automation.

* Note the optional use of the `peres` tool (Debian `pev` package)
which allows to retrieve the version number in a `setup.exe` installation file.
If this tool is available, a version number check is performed.

* You can use `7z` (Debian `p7zip-full` package)
or `exiftool` (Debian `libimage-exiftool-perl` package)
to retrieve the product version number.

Example (same result with the three command)
```bash
7z l tmp/Windows11InstallationAssistant.exe | grep '^ProductVersion:' | cut -f 2 -d ' '
peres -v tmp/Windows11InstallationAssistant.exe 2> /dev/null | grep '^Product Version:' | awk '{print $3}'
exiftool -ProductVersion tmp/Windows11InstallationAssistant.exe | awk '{print $4}'
```

Unfortunately, many installation programs `setup.exe` have no version
number (Product Version). This is a pity, as there is sometimes some
doubt as to the actual version of a program.

Similarly, some MSI packages have the version number in the comment or
subject line, but not all. It is therefore difficult to always validate
this version number. We can sometime use `msiextract` (or `7z`) to
extract an `.exe` file and then use `peres` on it!
Please devops, put always the version number clearly in the comment...

```bash
apt install make curl wget pev msitools p7zip-full libimage-exiftool-perl
```

## List of 157 packages

### Software packages

 |   | Software | Detail | &#127968; |   |
 | - | -------- | ------ | --------- | - |
 | 001 | [3D Slicer](3dslicer/README.md) | Visualization and analysis of medical image computing data sets | [&#127968;](https://www.slicer.org/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 002 | [7-Zip](7zip/README.md) | File archiver with a high compression ratio | [&#127968;](https://www.7-zip.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 003 | [AcrobatReader](acrobatreader/README.md) | Adobe PDF reader | [&#127968;](https://www.adobe.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 004 | [Advanced Renamer](advancedrenamer/README.md) | Rename multiple files and folders at once | [&#127968;](https://www.advancedrenamer.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 005 | [AnyDesk](anydesk/README.md) | Remote desktop application | [&#127968;](https://anydesk.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 006 | [Arduino IDE](arduinoide/README.md) | Integrated Development Environment for Arduino | [&#127968;](https://www.arduino.cc/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 007 | [Audacity](audacity/README.md) | Digital Audio Editor | [&#127968;](https://wiki.audacityteam.org/wiki/Audacity_Wiki_Home_Page) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 008 | [Autopsy](autopsy/README.md) | Digital forensics and recover platform | [&#127968;](https://www.autopsy.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 009 | [Avidemux](avidemux/README.md) | Video editor designed for simple cutting, filtering and encoding tasks | [&#127968;](http://fixounet.free.fr/avidemux/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 010 | [Balena Etcher](balenaetcher/README.md) | Flash OS images to SD cards & USB drives, safely and easily | [&#127968;](https://etcher.balena.io/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 011 | [Bandicut](bandicut/README.md) | Join and cut video | [&#127968;](https://www.bandicam.com/bandicut-video-cutter/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 012 | [Betterbird](betterbird/README.md) | Email client inspired by Thunderbird | [&#127968;](https://betterbird.eu/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 013 | [Bitvise SSH Client](bvsshclient/README.md) | Graphical SSH client | [&#127968;](https://www.bitvise.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 014 | [BleachBit](bleachbit/README.md) | Clean computer files and privacy manager | [&#127968;](https://www.bleachbit.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 015 | [Blender](blender/README.md) | 3D computer graphics software (animated films, virtual reality) | [&#127968;](https://www.blender.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 016 | [BlueKenue](bluekenue/README.md) | Tool for hydraulic modellers | [&#127968;](https://nrc.canada.ca/fr/recherche-developpement/produits-services/logiciels-applications/blue-kenuetm-logiciel-modelisateurs-hydrauliques) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 017 | [Brave](brave/README.md) | Web browser | [&#127968;](https://brave.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 018 | [CCleaner](ccleaner/README.md) | Clean computer files and register keys | [&#127968;](https://www.ccleaner.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 019 | [Chrome](chrome/README.md) | Google Chrome navigator | [&#127968;](https://www.google.com/chrome/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 020 | [Cisco AnyConnect](anyconnect/README.md) | Secure Client AnyConnect VPN suite | [&#127968;](https://www.cisco.com/c/en/us/security/vpn-endpoint-security-clients/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 021 | [CitrixWorkspace](citrixworkspace/README.md) | Citrix remote workspace client | [&#127968;](https://www.citrix.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 022 | [CloudCompare](cloudcompare/README.md) | 3D point cloud and mesh processing software | [&#127968;](https://www.cloudcompare.org) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 023 | [CrystalDiskInfo](crystaldiskinfo/README.md) | HDD/SSD utility software which supports a part of USB, RAID and NVMe | [&#127968;](https://crystalmark.info/en/software/crystaldiskinfo/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 024 | [CrystalDiskMark](crystaldiskmark/README.md) | Simple disk benchmark software | [&#127968;](https://crystalmark.info/en/software/crystaldiskmark/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 025 | [Darktable](darktable/README.md) | Photography application and raw developer | [&#127968;](https://www.darktable.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 026 | [Defraggler](defraggler/README.md) | Hard disk defragmentation utility | [&#127968;](https://www.ccleaner.com/defraggler) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 027 | [Dell Command Update](dellcmdupdate/README.md) | Update BIOS and Firmware for Dell computer | [&#127968;](https://www.dell.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 028 | [DigiCamControl](digicamcontrol/README.md) | Control your camera | [&#127968;](https://digicamcontrol.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 029 | [Digikam](digikam/README.md) | Image organizer and tag editor | [&#127968;](https://www.digikam.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 030 | [Docker Desktop](dockerdesktop/README.md) | Platform for creating, managing, and deploying containers | [&#127968;](https://www.docker.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 031 | [Engauge Digitizer](engaugedigitizer/README.md) | Digitalize curve image to data point | [&#127968;](https://markummitchell.github.io/engauge-digitizer/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 032 | [FastStone Image Viewer](fsimageviewer/README.md) | Image browser, converter and editor | [&#127968;](https://www.faststone.org/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 033 | [FileZilla](filezilla/README.md) | Graphical two panel FTP/SFTP client | [&#127968;](https://filezilla-project.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 034 | [FreeCAD](freecad/README.md) | Parametric 3D modeler (CAD) | [&#127968;](https://www.freecad.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 035 | [Freeplane](freeplane/README.md) | Tools for mind mapping | [&#127968;](https://www.freeplane.org/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 036 | [Gimp](gimp/README.md) | Image graphics editor | [&#127968;](https://www.gimp.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 037 | [GitForWindows](gitforwindows/README.md) | Git for the Windows OS | [&#127968;](https://gitforwindows.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 038 | [Gwyddion](gwyddion/README.md) | Data visualization and analysis for SPM | [&#127968;](http://gwyddion.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 039 | [HandBrake](handbrake/README.md) | Video converter | [&#127968;](https://handbrake.fr/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 040 | [HP Image Assistant](hpimageassist/README.md) | Assistance to IT System Administrators (HPIA) for HP computer | [&#127968;](https://www.hp.com/us-en/solutions/client-management-solutions.html) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 041 | [HP Support Assistant](hpsupportassist/README.md) | Assist for computer maintenance, software upgrades, troubleshooting problems | [&#127968;](https://support.hp.com/us-en/help/hp-support-assistant) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 042 | [Hurukai-Agent](hurukai/README.md) | HarfangLab EDR agent | [&#127968;](https://harfanglab.io/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 043 | [ImageJ](imagej/README.md) | Image processing program (Fiji Distribution) | [&#127968;](https://imagej.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 044 | [Inkscape](inkscape/README.md) | Vector graphics editor | [&#127968;](https://inkscape.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 045 | [KeepassXC](keepassxc/README.md) | Free and open-source password manager | [&#127968;](https://keepassxc.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 046 | [KiCad](kicad/README.md) | Electronic design automation | [&#127968;](https://www.kicad.org) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 047 | [K-Lite Codec Pack](klitecodec/README.md) | Vector graphics editor | [&#127968;](https://codecguide.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 048 | [Kopia](kopia/README.md) | Fast and Secure Open-Source Backup Software | [&#127968;](https://kopia.io/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 049 | [LibreOffice](libreoffice/README.md) | Libre Office suite based on the OpenDocument standard | [&#127968;](https://www.libreoffice.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 050 | [LibreOffice Previous Version ESR](libreofficeesr/README.md) | Libre Office suite based on the OpenDocument standard | [&#127968;](https://www.libreoffice.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 051 | [LightBulb](lightbulb/README.md) | Automatically adjusts screen gamma and color temperature during the day | [&#127968;](https://github.com/Tyrrrz/LightBulb) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 052 | [Lychee SLicer](lycheeslicer/README.md) | Slicer for Resin and Filament 3D Printers | [&#127968;](https://mango3d.io/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 053 | [MiKTeX](miktex/README.md) | TeX and LaTeX distribution | [&#127968;](https://miktex.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 054 | [Mozilla Firefox](firefox/README.md) | Web navigator | [&#127968;](https://www.mozilla.org) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 055 | [Mozilla Thunderbird](thunderbird/README.md) | Mail reader | [&#127968;](https://www.thunderbird.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 056 | [MS Edge](msedge/README.md) | Microsoft Edge (Chrome) navigator | [&#127968;](https://www.microsoft.com/en-us/edge/business) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 057 | [MS Teams](msteams/README.md) | Microsoft Videoconferencing and communication platform | [&#127968;](https://www.microsoft.com/fr-fr/microsoft-teams/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 058 | [MSVC Build Tools](vsbuild/README.md) | Microsoft Visual Studio Build Tools | [&#127968;](https://visualstudio.microsoft.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 059 | [MS VSCode](vscode/README.md) | Microsoft Source-code editor | [&#127968;](https://code.visualstudio.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 060 | [Nextcloud](nextcloud/README.md) | Cloud Suite agent | [&#127968;](https://nextcloud.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 061 | [Notepad++](notepadpp/README.md) | Text editor | [&#127968;](https://notepad-plus-plus.org) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 062 | [OBS Studio](obsstudio/README.md) | Screencasting and streaming application | [&#127968;](https://obsproject.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 063 | [OCSInventory-Agent](ocsinventory-agent/README.md) | Windows Agent for OCS-Inventory | [&#127968;](https://ocsinventory-ng.org) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 064 | [Octave](octave/README.md) | Scientific computing and numerical computation | [&#127968;](https://octave.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 065 | [Omnissa Horizon Client](omnissahorizon/README.md) | Virtual desktop, Client for VDI Omnissa (VMware) Horizon | [&#127968;](https://customerconnect.omnissa.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 066 | [OnlyOffice](onlyoffice/README.md) | Desktop offline office suite version | [&#127968;](https://www.onlyoffice.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 067 | [OpenShot](openshot/README.md) | Open-source video editor | [&#127968;](https://www.openshot.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 068 | [OpenVPN Connect](openvpn/README.md) | Virtual Private Network (VPN) SSL Client | [&#127968;](https://openvpn.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 069 | [Optgeo](optgeo/README.md) | Simulating two-dimensional geometric optics | [&#127968;](http://jeanmarie.biansan.free.fr/optgeo.html) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 070 | [ParaView](paraview/README.md) | Vector graphics editor | [&#127968;](https://www.paraview.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 071 | [PDF4QT](pdf4qt/README.md) | PDF editor | [&#127968;](https://jakubmelka.github.io/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 072 | [PDF Arranger](pdfarranger/README.md) | Merge, split, rotate, and crop PDF documents | [&#127968;](https://pdfarranger.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 073 | [PDFCreator](pdfcreator/README.md) | Create PDF file | [&#127968;](https://www.pdfforge.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 074 | [PDFsam Basic](pdfsam/README.md) | Split, merge, extract PDF files | [&#127968;](https://pdfsam.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 075 | [Picocrypt-NG](picocrypt/README.md) | Secure encryption tool (Crypt files) | [&#127968;](https://github.com/Picocrypt-NG/Picocrypt-NG/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 076 | [Proton Mail Bridge](protonmailbridge/README.md) | Secure messaging client | [&#127968;](https://proton.me/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 077 | [Prusa Slicer](prusaslicer/README.md) | Slicer and converts 3D models (STL, OBJ, AMF) into G-code instructions for FFF printers | [&#127968;](https://www.prusa3d.com) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 078 | [Pulsar-Edit](pulsar/README.md) | text editor | [&#127968;](https://pulsar-edit.dev) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 079 | [PuTTY](putty/README.md) | SSH Client | [&#127968;](https://www.chiark.greenend.org.uk/~sgtatham/putty/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 080 | [Python](python/README.md) | General-purpose dynamic programming language | [&#127968;](https://www.python.org/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 081 | [Raise3D ideaMaker](ideamaker/README.md) | Slicer Software (3D printing) | [&#127968;](https://www.raise3d.eu/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 082 | [Recuva](recuva/README.md) | Recovers files on Windows computer | [&#127968;](https://www.ccleaner.com/recuva) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 083 | [RocketChat](rocketchat/README.md) | Chat desktop client for RocketChat servers | [&#127968;](https://www.rocket.chat/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 084 | [RStudio](rstudio/README.md) | Integrated development environment for R (include R) | [&#127968;](https://github.com/rstudio/rstudio,) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 085 | [RTools](rtools/README.md) | Extend R language from source packages | [&#127968;](https://cran.r-project.org/bin/windows/Rtools/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 086 | [Signal-Desktop](signaldesktop/README.md) | Encrypted instant messaging, voice, and video calls | [&#127968;](https://signal-desktop.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 087 | [SimpleTruss](simpletruss/README.md) | Drawing and calculating simple lattices | [&#127968;](http://www.apartmina.cz/simpletruss/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 088 | [Speccy](speccy/README.md) | Display hardware computer information | [&#127968;](https://www.ccleaner.com/speccy) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 089 | [SSHFS-Win](sshfs-win/README.md) | Connect network drive on an SSH/SFTP server | [&#127968;](https://github.com/billziss-gh/sshfs-win) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 090 | [Stormshield SSL VPN Client](stormshieldvpn/README.md) | VPN client for Stormshield network security products | [&#127968;](https://www.stormshield.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 091 | [SumatraPDF](sumatrapdf/README.md) | Free and open-source document viewer (PDF, DjVu, EPUB...) | [&#127968;](https://www.sumatrapdfreader.org/free-pdf-reader) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 092 | [Sysinternals Suite](sysinternals/README.md) | Technical resources and utilities to manage, diagnose and monitor a Windows environment | [&#127968;](http://technet.microsoft.com/sysinternals) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 093 | [Tabby](tabby/README.md) | Modern terminal for local shells, SSH, etc | [&#127968;](https://tabby.sh/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 094 | [Tchap Desktop](tchapdesktop/README.md) | French instant messaging service | [&#127968;](https://www.tchap.gouv.fr/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 095 | [TeamViewer](teamviewer/README.md) | Remote access and remote control | [&#127968;](https://www.teamviewer.com) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 096 | [Telegram Messenger](telegram/README.md) | Desktop Instant messaging application | [&#127968;](https://telegram.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 097 | [TeraCopy](teracopy/README.md) | Reliable file copying, even when interrupted | [&#127968;](https://codesector.com/teracopy) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 098 | [TexMaker](texmaker/README.md) | Free cross-platform LaTeX editor | [&#127968;](https://www.xm1math.net/texmaker/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 099 | [TeXnicCenter](texniccenter/README.md) | IDE for the LaTeX typesetting language | [&#127968;](https://www.texniccenter.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 100 | [TigerVNC](tigervnc/README.md) | Virtual Network Computing (VNC) client | [&#127968;](https://tigervnc.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 101 | [TortoiseSVN](tortoisesvn/README.md) | Subversion Client | [&#127968;](https://tortoisesvn.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 102 | [UltiMaker Cura](ultimakercura/README.md) | 3D printing software | [&#127968;](https://ultimaker.com) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 103 | [Ultracopier](ultracopier/README.md) | File-copying software | [&#127968;](https://ultracopier.herman-brule.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 104 | [VeraCrypt](veracrypt/README.md) | Crypt disk and volume (USK key) | [&#127968;](https://veracrypt.fr/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 105 | [VirtualBox7](virtualbox/README.md) | Oracle Hypervisor for virtual machines | [&#127968;](https://www.virtualbox.org/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 106 | [VisIt](visit/README.md) | Interactive, scalable, visualization, animation and analysis tool | [&#127968;](https://visit-dav.github.io/visit-website/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 107 | [VLC](vlc/README.md) | VideoLAN media player Client | [&#127968;](https://www.videolan.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 108 | [VMware Workstation Player](vmwareplayer/README.md) | Virtualization software for computers | [&#127968;](https://www.vmware.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 109 | [VOSviewer](vosviewer/README.md) | Constructing and visualizing bibliometric networks | [&#127968;](https://www.vosviewer.com) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 110 | [Webex](webex/README.md) | Cisco Web conferencing and videoconferencing Client | [&#127968;](https://www.webex.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 111 | [WinDirStat](windirstat/README.md) | Disk usage viewer and cleanup tool | [&#127968;](https://windirstat.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 112 | [WinMerge](winmerge/README.md) | Diff between two or three files | [&#127968;](https://winmerge.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 113 | [WinSCP](winscp/README.md) | SCP and SFTP file transfert | [&#127968;](https://winscp.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 114 | [Wireshark](wireshark/README.md) | Network Packet Analyser | [&#127968;](https://wireshark.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 115 | [X2GoClient](x2goclient/README.md) | Client Windows for X2GO (NX) Linux remote desktop | [&#127968;](https://wiki.x2go.org/doku.php/start) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 116 | [XMind](xmind/README.md) | Mind mapping and collaboration application | [&#127968;](https://xmind.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 117 | [XnViewMP](xnviewmp/README.md) | Image viewer, browser and converter | [&#127968;](https://www.xnview.com) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 118 | [Xournal++](xournalpp/README.md) | PDF annotate and hand note-taking software | [&#127968;](https://github.com/xournalpp/xournalpp) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 119 | [Zoom](zoom/README.md) | Web Conference Client | [&#127968;](https://zoom.us/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 120 | [Zotero](zotero/README.md) | Manage bibliographic data | [&#127968;](https://www.zotero.org/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |

### Uninstall packages

 |   | Uninstall | Detail | &#127968; |   |
 | - | -------- | ------ | --------- | - |
 | 001 | [AcrobatReader (Uninstall)](acrobatreader/README.md) | Adobe PDF reader | [&#127968;](https://www.adobe.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 002 | [AnyDesk (Uninstall)](anydesk/README.md) | Remote desktop application | [&#127968;](https://anydesk.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 003 | [Betterbird (Uninstall)](betterbird/README.md) | Email client inspired by Thunderbird | [&#127968;](https://betterbird.eu/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 004 | [Brave (Uninstall)](brave/README.md) | Web browser | [&#127968;](https://brave.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 005 | [CCleaner (Uninstall)](ccleaner/README.md) | Clean computer files and register keys | [&#127968;](https://www.ccleaner.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 006 | [Chrome (Uninstall)](chrome/README.md) | Google Chrome navigator | [&#127968;](https://www.google.com/chrome/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 007 | [CrystalDiskInfo (Uninstall)](crystaldiskinfo/README.md) | HDD/SSD utility software which supports a part of USB, RAID and NVMe | [&#127968;](https://crystalmark.info/en/software/crystaldiskinfo/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 008 | [CrystalDiskMark (Uninstall)](crystaldiskmark/README.md) | Simple disk benchmark software | [&#127968;](https://crystalmark.info/en/software/crystaldiskmark/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 009 | [Dell Bios Utility (Uninstall)](dellbiosutil-uninstall/README.md) | DBUtil Removal Utility following Dell Security Advisory DSA-2021-088 and DSA-2021-152 | [&#127968;](https://www.dell.com/support/home/en-us/drivers/driversdetails?driverid=8gg09&lwp=rt) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 010 | [FlashPlayer (Uninstall)](flashplayer-uninstall/README.md) | Remove all version of Adobe Flash Player | [&#127968;](https://www.adobe.com/products/flashplayer/end-of-life.html) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 011 | [Gwyddion (Uninstall)](gwyddion/README.md) | Data visualization and analysis for SPM | [&#127968;](http://gwyddion.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 012 | [Java JRE (Uninstall)](javajre8-uninstall/README.md) | Remove version 7 and 8 of Java Runtime Environment | [&#127968;](https://www.oracle.com/java/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 013 | [Kaspersky Endpoint (Uninstall)](kaspersky-uninstall/README.md) | Silent remove Kaspersky Endpoint | [&#127968;](https://gitlab.in2p3.fr/resinfo-gt/swmb/resinfo-swmb/-/tree/master/dists/uninstall-kaspersky) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 014 | [Mozilla Thunderbird (Uninstall)](thunderbird/README.md) | Mail reader | [&#127968;](https://www.thunderbird.net/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 015 | [MSVC Build Tools (Uninstall)](vsbuild/README.md) | Microsoft Visual Studio Build Tools | [&#127968;](https://visualstudio.microsoft.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 016 | [MS VSCode (Uninstall)](vscode/README.md) | Microsoft Source-code editor | [&#127968;](https://code.visualstudio.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 017 | [NordVPN (Uninstall)](nordvpn-uninstall/README.md) | Lithuanian VPN service | [&#127968;](https://nordvpn.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 018 | [Stormshield SSL VPN Client (Uninstall)](stormshieldvpn/README.md) | VPN client for Stormshield network security products | [&#127968;](https://www.stormshield.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 019 | [Tabby (Uninstall)](tabby/README.md) | Modern terminal for local shells, SSH, etc | [&#127968;](https://tabby.sh/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 020 | [TeamViewer (Uninstall)](teamviewer/README.md) | Remote access and remote control | [&#127968;](https://www.teamviewer.com) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 021 | [TeraCopy (Uninstall)](teracopy/README.md) | Reliable file copying, even when interrupted | [&#127968;](https://codesector.com/teracopy) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 022 | [VOSviewer (Uninstall)](vosviewer/README.md) | Constructing and visualizing bibliometric networks | [&#127968;](https://www.vosviewer.com) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 023 | [Webex (Uninstall)](webex/README.md) | Cisco Web conferencing and videoconferencing Client | [&#127968;](https://www.webex.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 024 | [XMind (Uninstall)](xmind/README.md) | Mind mapping and collaboration application | [&#127968;](https://xmind.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 025 | [Zoom (Uninstall)](zoom/README.md) | Web Conference Client | [&#127968;](https://zoom.us/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |

### Action packages

 |   | Action | Detail | &#127968; |   |
 | - | -------- | ------ | --------- | - |
 | 001 | [Check WithSecure Hotfixes (Action)](check-withsecurehotfixes/README.md) | Test the deployment of updates | [&#127968;](https://www.withsecure.com/) | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 002 | [Clean Windows System (Action)](action-windowscleanspace/README.md) | Clean folder like WinSxS |  | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 003 | [Run Reboot (Action)](action-reboot/README.md) | Restart the computer |  | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 004 | [Run Reboot if pending (Action)](action-rebootifpending/README.md) | Restart computer if actions in progress remain pending |  | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 005 | [Run Shutdown (Action)](action-shutdown/README.md) | Poweroff the computer |  | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 006 | [Update MS Visual Redistributable (Action)](update-visualredist/README.md) | Microsoft Visual C++ Redistributable Library update for all version | [&#127968;](https://learn.microsoft.com/fr-fr/cpp/windows/latest-supported-vc-redist) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 007 | [Update MS Windows Desktop Runtime (Action)](update-windeskruntime/README.md) | Runtime engine for Microsoft .NET desktop applications update for all 64 bits version | [&#127968;](https://dotnet.microsoft.com/) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 008 | [Update OS and BIOS (Action)](update-osbios/README.md) | Force Windows and DELL/HP BIOS to update now |  | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 009 | [Windows11 Force 25H2 (Action)](action-windows11force25h2/README.md) | Upgrade Windows 11 to 25H2 |  | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 010 | [Windows11 Force 26H2 (Action)](action-windows11force26h2/README.md) | Upgrade Windows 11 to 26H2 |  | [🄯](https://en.wikipedia.org/wiki/Free_license "Free/Libre Software") |
 | 011 | [Windows11FullUpgrade (Action)](action-windows11fullupgrade/README.md) | Full Upgrade Windows 10 or 11 to the last version of Windows 11 | [&#127968;](https://www.microsoft.com/software-download/windows11) | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |
 | 012 | [Windows11Update (Action)](action-windows11update/README.md) | Force Windows update in batch mode |  | [©](https://en.wikipedia.org/wiki/Proprietary_software "Proprietary/Close Software") |

### List of 1 obsolete packages

 |   | Software | Detail | Date |
 | - | -------- | ------ | ---- |
 | 001 | [Skype](_obsolete/skype/README.md) | VoIP and Videoconferencing Client | 2025/05 |

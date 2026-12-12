
REM
REM   AcrobatReader
REM

REM Name
SET "softname=AcrobatReader"

SET "logdir=__LOGDIR__"
IF NOT EXIST "%logdir%" (
  MKDIR "%logdir%"
)
CALL :BEGIN 1> "%logdir%\%softname%.log" 2>&1
EXIT /B

:BEGIN

@ECHO [BEGIN] %date%-%time%

SET "softversion=__VERSION__"
SET "qexeadmin=__QEXEADMIN__"
SET "MAX_RETRY=1"
SET "mainexe=%ProgramFiles%\Adobe\Acrobat DC\Acrobat\Acrobat.exe"


@ECHO [INFO] Kill running process
TASKKILL /T /F /IM Acrobat.exe /IM AcroCEF.exe /IM AdobeCollabSync.exe  || VER >NUL


@ECHO [INFO] Search PowerShell
SET "pwrsh=%WINDIR%\System32\WindowsPowerShell\V1.0\powershell.exe"
IF EXIST "%WINDIR%\Sysnative\WindowsPowerShell\V1.0\powershell.exe" SET "pwrsh=%WINDIR%\Sysnative\WindowsPowerShell\V1.0\powershell.exe"

@ECHO [INFO] Add rights
%pwrsh% Set-ExecutionPolicy RemoteSigned -Force -Scope LocalMachine

@ECHO [INFO] Unblock PowerShell Script
%pwrsh% "Unblock-File -Path .\*.ps1"
SET "RETURNCODE=0"


:QEXEADMRESET
IF "%qexeadmin%"=="false" (
  FOR %%F in ("%mainexe:;=" "%") do (
    IF EXIST "%%~F" (
      @ECHO [INFO] Reset ACL on %%~F
      icacls "%%~F" /reset || VER >NUL
    )
  )
)


@ECHO [INFO] Execute pre-install script
%pwrsh% -File ".\pre-install.ps1" 1> "%logdir%\%softname%-PS1.log" 2>&1
IF "%ERRORLEVEL%"=="147" (
  GOTO REINSTALL
  REM GOTO UPDATE
) ELSE (
  IF "%ERRORLEVEL%"=="146" (
    VER >NUL
    @ECHO [INFO] Already installed %softname% at same or newer version
    GOTO POSTINSTALL
  )
)
GOTO REINSTALL


:UPDATE
@ECHO [INFO] Silent Update %softname%
IF NOT EXIST "AcroRdrDCx64Upd%softversion%.msp" (
  @ECHO [ERROR] Updater is not in the archive!
  SET "RETURNCODE=149"
  GOTO END
)
ScriptRunner.exe -appvscript MsiExec.exe /update AcroRdrDCx64Upd%softversion%.msp /norestart /quiet ALLUSERS=1 EULA_ACCEPT=YES DISABLEDESKTOPSHORTCUT=1 DISABLE_ARM_SERVICE_INSTALL=1 /L*V "%logdir%\%softname%-MSP.log" -appvscriptrunnerparameters -wait -timeout=600
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"
GOTO POSTINSTALL


:REINSTALL
@ECHO [INFO] Silent Install %softname%
IF NOT EXIST "AcroRdrDCx64%softversion%_MUI.exe" (
  @ECHO [ERROR] Installer is not in the archive!
  SET "RETURNCODE=149"
  GOTO END
)
ScriptRunner.exe -appvscript AcroRdrDCx64%softversion%_MUI.exe /sAll /rs /msi /norestart /quiet ALLUSERS=1 EULA_ACCEPT=YES DISABLEDESKTOPSHORTCUT=1 DISABLE_ARM_SERVICE_INSTALL=1 /L*V "%logdir%\%softname%-MSI.log" -appvscriptrunnerparameters -wait -timeout=900
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"

@ECHO [INFO] Check if installed
IF EXIST "%ProgramFiles%\Adobe\Acrobat DC\Acrobat\Acrobat.exe" (
  GOTO POSTINSTALL
) ELSE (
  IF "%MAX_RETRY%"=="0" (
    @ECHO [ERROR] MAX_RETRY installation done and no %softname%
    SET "RETURNCODE=140"
    GOTO END
  ) ELSE (
    @ECHO [WARN] Try installation again
    SET /A MAX_RETRY-=1
    GOTO REINSTALL
  )
)


:POSTINSTALL
@ECHO [INFO] Execute post-install script
IF EXIST ".\pre-install.ps1" (
  IF EXIST ".\post-install.ps1" %pwrsh% -File ".\post-install.ps1" 1>> "%logdir%\%softname%-PS1.log" 2>&1
) ELSE (
  IF EXIST ".\post-install.ps1" %pwrsh% -File ".\post-install.ps1" 1> "%logdir%\%softname%-PS1.log" 2>&1
)
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"


IF "%RETURNCODE%"=="142" (
  IF NOT "%MAX_RETRY%"=="0" (
    @ECHO [INFO] Try install again because Version is actually an old one
    SET "RETURNCODE=0"
    GOTO REINSTALL
  )
)


@ECHO [INFO] Remove AdobeCollabSync
IF EXIST "%ProgramFiles%\Adobe\Acrobat DC\Acrobat\AdobeCollabSync.exe" (
  IF EXIST "%ProgramFiles%\Adobe\Acrobat DC\Acrobat\AdobeCollabSync.exe.org" DEL /F /Q "%ProgramFiles%\Adobe\Acrobat DC\Acrobat\AdobeCollabSync.exe.org"
  RENAME "%ProgramFiles%\Adobe\Acrobat DC\Acrobat\AdobeCollabSync.exe" "AdobeCollabSync.exe.org"
)

@ECHO [INFO] Remove desktop shortcut
IF EXIST "%PUBLIC%\Desktop\Adobe*Reader*.lnk"          DEL /F /Q "%PUBLIC%\Desktop\Adobe*Reader*.lnk"
IF EXIST "%ALLUSERSPROFILE%\Desktop\Adobe*Reader*.lnk" DEL /F /Q "%ALLUSERSPROFILE%\Desktop\Adobe*Reader*.lnk"
IF EXIST "%PUBLIC%\Desktop\Adobe*Acrobat.lnk"           DEL /F /Q "%PUBLIC%\Desktop\Adobe*Acrobat.lnk"
IF EXIST "%ALLUSERSPROFILE%\Desktop\Adobe*Acrobat.lnk"  DEL /F /Q "%ALLUSERSPROFILE%\Desktop\Adobe*Acrobat.lnk"


:QEXEADMDENY
IF "%qexeadmin%"=="false" (
  FOR %%F in ("%mainexe:;=" "%") do (
    IF EXIST "%%~F" (
      @ECHO [INFO] Restrict ACL for admin on %%~F
      icacls "%%~F" /deny "*S-1-5-32-544:(X)" || VER >NUL
    )
  )
)


:END
@ECHO [END] %date%-%time%
EXIT %RETURNCODE%

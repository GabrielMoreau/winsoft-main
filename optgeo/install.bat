
REM
REM   Optgeo
REM

REM Name
SET "softname=Optgeo"

SET "logdir=__LOGDIR__"
IF NOT EXIST "%logdir%" (
  MKDIR "%logdir%"
)
CALL :BEGIN 1> "%logdir%\%softname%.log" 2>&1
EXIT /B

:BEGIN

@ECHO [BEGIN] %date%-%time%

REM Version parameter (auto update by Makefile)
SET "softversion=__VERSION__"
SET "softexe=installateuroptgeo_%softversion%.exe"


@ECHO [INFO] Search PowerShell
SET "pwrsh=%WINDIR%\System32\WindowsPowerShell\V1.0\powershell.exe"
IF EXIST "%WINDIR%\Sysnative\WindowsPowerShell\V1.0\powershell.exe" SET "pwrsh=%WINDIR%\Sysnative\WindowsPowerShell\V1.0\powershell.exe"

@ECHO [INFO] Add rights
%pwrsh% Set-ExecutionPolicy RemoteSigned -Force -Scope LocalMachine

@ECHO [INFO] Unblock PowerShell Script
%pwrsh% "Unblock-File -Path .\*.ps1"
SET "RETURNCODE=0"


@ECHO [INFO] Execute pre-install script
IF EXIST ".\pre-install.ps1" %pwrsh% -File ".\pre-install.ps1" 1> "%logdir%\%softname%-PS1.log" 2>&1
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"


@ECHO [INFO] Uninstall previous version if exist
IF EXIST "%ProgramFiles%\FileZilla FTP Client\uninstall.exe" (
  ScriptRunner.exe -appvscript "%ProgramFiles%\FileZilla FTP Client\uninstall.exe" /S -appvscriptrunnerparameters -wait -timeout=300
  IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"
)
IF EXIST "%ProgramFiles%\FileZilla FTP Client\uninstall.exe" (
  ScriptRunner.exe -appvscript "%ProgramFiles%\FileZilla FTP Client\uninstall.exe" /S -appvscriptrunnerparameters -wait -timeout=300
  IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"
)
IF EXIST "%ProgramFiles(x86)%\FileZilla FTP Client\uninstall.exe" (
  ScriptRunner.exe -appvscript "%ProgramFiles(x86)%\FileZilla FTP Client\uninstall.exe" /S -appvscriptrunnerparameters -wait -timeout=300
  IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"
)
IF EXIST "%ProgramFiles(x86)%\FileZilla FTP Client\uninstall.exe" (
  ScriptRunner.exe -appvscript "%ProgramFiles(x86)%\FileZilla FTP Client\uninstall.exe" /S -appvscriptrunnerparameters -wait -timeout=300
  IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"
)


@ECHO [INFO] Silent install %softname%
ScriptRunner.exe -appvscript "%softexe%" /VERYSILENT /NORESTART -appvscriptrunnerparameters -wait -timeout=300
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"


:POSTINSTALL
@ECHO [INFO] Execute post-install script
IF EXIST ".\pre-install.ps1" (
  IF EXIST ".\post-install.ps1" %pwrsh% -File ".\post-install.ps1" 1>> "%logdir%\%softname%-PS1.log" 2>&1
) ELSE (
  IF EXIST ".\post-install.ps1" %pwrsh% -File ".\post-install.ps1" 1> "%logdir%\%softname%-PS1.log" 2>&1
)
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"


:END
@ECHO [END] %date%-%time%
EXIT %RETURNCODE%

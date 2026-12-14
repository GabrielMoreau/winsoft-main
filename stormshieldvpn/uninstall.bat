
REM
REM   Uninstall-StormshieldVPN Client
REM

REM Name
SET "softname=Uninstall-StormshieldVPN"

SET "logdir=__LOGDIR__"
IF NOT EXIST "%logdir%" (
  MKDIR "%logdir%"
)
CALL :BEGIN 1> "%logdir%\%softname%.log" 2>&1
EXIT /B

:BEGIN

@ECHO [BEGIN] %date%-%time%


@ECHO [INFO] Search PowerShell
SET "pwrsh=%WINDIR%\System32\WindowsPowerShell\V1.0\powershell.exe"
IF EXIST "%WINDIR%\Sysnative\WindowsPowerShell\V1.0\powershell.exe" SET "pwrsh=%WINDIR%\Sysnative\WindowsPowerShell\V1.0\powershell.exe"

@ECHO [INFO] Add rights
%pwrsh% Set-ExecutionPolicy RemoteSigned -Force -Scope LocalMachine

@ECHO [INFO] Unblock PowerShell Script
%pwrsh% "Unblock-File -Path .\*.ps1"
SET "RETURNCODE=0"


@ECHO [INFO] Execute pre-remove script
%pwrsh% -File ".\pre-remove.ps1" 1> "%logdir%\%softname%-PS1.log" 2>&1
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"


:POSTINSTALL
@ECHO [INFO] Execute post-remove script
IF EXIST ".\pre-remove.ps1" (
  IF EXIST ".\post-remove.ps1" %pwrsh% -File ".\post-remove.ps1" 1>> "%logdir%\%softname%-PS1.log" 2>&1
) ELSE (
  IF EXIST ".\post-remove.ps1" %pwrsh% -File ".\post-remove.ps1" 1> "%logdir%\%softname%-PS1.log" 2>&1
)
IF "%RETURNCODE%"=="0" SET "RETURNCODE=%ERRORLEVEL%"


:END
@ECHO [END] %date%-%time%
EXIT %RETURNCODE%

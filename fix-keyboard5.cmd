@echo off
setlocal EnableExtensions
set "LOG=%~dp0keyboard-fix5.log"
set "SYS=%SystemRoot%\System32"
set "HERE=%~dp0"

> "%LOG%" echo Bind real ACPI FUJ0309 / PNP0320 to i8042prt
>> "%LOG%" echo %DATE% %TIME%
>> "%LOG%" echo.

call :log "=== remove fake ROOT PS/2 (conflicts with real keyboard) ==="
call :run "%SYS%\pnputil.exe" /remove-device "ROOT\*PNP0303\0000"

call :log "=== install kbdps2.inf from Windows\inf ==="
copy /y "%HERE%kbdps2.inf" "%SystemRoot%\inf\kbdjpn.inf" >> "%LOG%" 2>&1
copy /y "%HERE%kbdps2.inf" "%SystemRoot%\inf\kbdps2.inf" >> "%LOG%" 2>&1
call :run "%SYS%\pnputil.exe" /add-driver "%SystemRoot%\inf\kbdjpn.inf" /install
if exist "%SystemRoot%\inf\kbdps2.inf" call :run "%SYS%\pnputil.exe" /add-driver "%SystemRoot%\inf\kbdps2.inf" /install

call :log "=== scan ==="
call :run "%SYS%\pnputil.exe" /scan-devices

call :log "=== FUJ0309 after ==="
call :run "%SYS%\pnputil.exe" /enum-devices /instanceid "ACPI\FUJ0309\3&A5C7842&0" /ids
call :run "%SYS%\pnputil.exe" /enum-devices /class Keyboard
call :run "%SYS%\pnputil.exe" /enum-devices /problem
call :run "%SYS%\sc.exe" query i8042prt
reg query "HKLM\SYSTEM\CurrentControlSet\Services\i8042prt\Enum" >> "%LOG%" 2>&1

call :log "done"
type "%LOG%"
echo.
echo Log: %LOG%
echo Try the built-in keyboard now.
pause
goto :eof

:log
echo %~1
>> "%LOG%" echo %~1
goto :eof

:run
echo ^> %*
>> "%LOG%" echo ^> %*
%* >> "%LOG%" 2>&1
>> "%LOG%" echo exit %ERRORLEVEL%
>> "%LOG%" echo.
goto :eof

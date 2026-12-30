@echo off
setlocal
pushd "%~dp0" || exit /b 1
if exist "Blender-Sources.zip" goto verify
set "work=Art-%RANDOM%-%RANDOM%.tmp"
if exist "%work%" goto fail
copy /b Blender-Sources.zip.001+Blender-Sources.zip.002+Blender-Sources.zip.003+Blender-Sources.zip.004+Blender-Sources.zip.005+Blender-Sources.zip.006+Blender-Sources.zip.007+Blender-Sources.zip.008+Blender-Sources.zip.009+Blender-Sources.zip.010+Blender-Sources.zip.011+Blender-Sources.zip.012+Blender-Sources.zip.013+Blender-Sources.zip.014+Blender-Sources.zip.015+Blender-Sources.zip.016+Blender-Sources.zip.017 "%work%" >nul
if errorlevel 1 goto fail
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $f=[IO.File]::OpenRead((Join-Path (Get-Location).Path $env:work)); try { $sha=[BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($f)).Replace('-','') } finally { $f.Dispose() }; if ($sha -ne '16dad723b781fe7432f1c2f95d723e958bbb1c7cc59d801c3a4b53686ab5284d') { exit 1 }"
if errorlevel 1 goto fail
ren "%work%" Blender-Sources.zip
if errorlevel 1 goto fail
goto ok
:verify
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $f=[IO.File]::OpenRead((Join-Path (Get-Location).Path 'Blender-Sources.zip')); try { $sha=[BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($f)).Replace('-','') } finally { $f.Dispose() }; if ($sha -ne '16dad723b781fe7432f1c2f95d723e958bbb1c7cc59d801c3a4b53686ab5284d') { exit 1 }"
if errorlevel 1 goto fail
:ok
echo Verified. Extract Blender-Sources.zip to a new folder. No project files have been overwritten.
popd
if /i not "%~1"=="quiet" pause
exit /b 0
:fail
echo Check archive parts, space, and existing ZIP file.
popd
if /i not "%~1"=="quiet" pause
exit /b 1

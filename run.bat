@echo off
setlocal

rem Usage: run.bat [debug|release|relwithdebinfo]   (default: release)
set "PRESET=%~1"
if "%PRESET%"=="" set "PRESET=release"
set "EXE_PATH=build\%PRESET%\RayTracing1.exe"

rem The presets use Ninja + MSVC, which need the Visual Studio developer environment.
rem If it is not loaded yet (plain cmd or double-click), find Visual Studio and load it.
where cl >nul 2>nul
if %ERRORLEVEL% EQU 0 goto :env_ready

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto :no_vs
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VS_PATH=%%i"
if not defined VS_PATH goto :no_vs
call "%VS_PATH%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64 -no_logo

:env_ready
echo [1/3] Configuring CMake (preset: %PRESET%)...
cmake --preset %PRESET%
if %ERRORLEVEL% NEQ 0 goto :build_failed

echo [2/3] Building the project...
cmake --build --preset %PRESET%
if %ERRORLEVEL% NEQ 0 goto :build_failed

rem The renderer writes to images\output.png and does not create the folder itself.
if not exist images mkdir images

echo [3/3] Running the engine...
echo.
"%EXE_PATH%"
goto :end

:no_vs
echo Error: Visual Studio with the C++ workload was not found.
goto :end

:build_failed
echo.
echo Error: Build failed. The executable will not start.

:end
pause

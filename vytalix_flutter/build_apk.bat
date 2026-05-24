@echo off
cd d:\E\MobileApplication\Project\vytalix_flutter
echo Killing locking processes (java, dart)...
taskkill /F /IM java.exe 2>nul
taskkill /F /IM dart.exe 2>nul
timeout /t 2 >nul

echo Checking if flutter is available...
call flutter --version
if %ERRORLEVEL% neq 0 (
    echo Flutter is not found in PATH!
    exit /B 1
)

echo Deleting cache folders (.dart_tool, build, android/.gradle)...
if exist .dart_tool (
    echo Deleting .dart_tool...
    rmdir /s /q .dart_tool
)
if exist build (
    echo Deleting build folder...
    rmdir /s /q build
)
if exist android\.gradle (
    echo Deleting android\.gradle...
    rmdir /s /q android\.gradle
)
if exist android\.kotlin (
    echo Deleting android\.kotlin...
    rmdir /s /q android\.kotlin
)

echo Running flutter clean...
call flutter clean
if %ERRORLEVEL% neq 0 (
    echo flutter clean failed with error %ERRORLEVEL%
    exit /B %ERRORLEVEL%
)
echo Running flutter pub get...
call flutter pub get
if %ERRORLEVEL% neq 0 (
    echo flutter pub get failed with error %ERRORLEVEL%
    exit /B %ERRORLEVEL%
)

echo Generating Launcher Icons...
call flutter pub run flutter_launcher_icons
if %ERRORLEVEL% neq 0 (
    echo flutter_launcher_icons failed with error %ERRORLEVEL%
    exit /B %ERRORLEVEL%
)

echo Running flutter build apk --release...
call flutter build apk --release
if %ERRORLEVEL% neq 0 (
    echo flutter build apk failed with error %ERRORLEVEL%
    exit /B %ERRORLEVEL%
)
echo APK Build Successful!

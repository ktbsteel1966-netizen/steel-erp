@echo off
REM ============================================================
REM  Steel ERP - build the Android APK on Windows (one click)
REM  Needs: Node.js LTS and Android Studio (installed once).
REM  Result: SteelERP-debug.apk in this folder.
REM ============================================================
setlocal
cd /d "%~dp0"

where node >nul 2>nul || (echo [!] Node.js is not installed. Get the LTS version from https://nodejs.org and run this again. & pause & exit /b 1)

REM Java: use the one that ships inside Android Studio if JAVA_HOME is not set
if "%JAVA_HOME%"=="" if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\java.exe" set "JAVA_HOME=%ProgramFiles%\Android\Android Studio\jbr"
if "%JAVA_HOME%"=="" (echo [!] Java not found. Install Android Studio from https://developer.android.com/studio, open it once, then run this again. & pause & exit /b 1)

REM Android SDK: Android Studio's default location
if "%ANDROID_HOME%"=="" set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
if not exist "%ANDROID_HOME%\platforms" (echo [!] Android SDK not found at %ANDROID_HOME%. Open Android Studio once and let it install the SDK. & pause & exit /b 1)

echo.
echo [1/6] Installing Capacitor (first time only, needs internet)...
call npm install || goto :fail

echo [2/6] Copying the ERP into the app (desktop folder is not changed)...
call node scripts\sync-web.mjs || goto :fail

echo [3/6] Creating the Android project...
if not exist android\app (call npx cap add android || goto :fail)
echo sdk.dir=%ANDROID_HOME:\=\\%> android\local.properties

echo [4/6] App icon and splash screen...
call npx @capacitor/assets generate --android || goto :fail
call node scripts\patch-android.mjs || goto :fail

echo [5/6] Syncing...
call npx cap sync android || goto :fail

echo [6/6] Building the APK (the first build downloads Gradle files and takes several minutes)...
pushd android
call gradlew.bat assembleDebug || (popd & goto :fail)
popd
copy /y android\app\build\outputs\apk\debug\app-debug.apk SteelERP-debug.apk >nul || goto :fail

echo.
echo ============================================================
echo  Done: %CD%\SteelERP-debug.apk
echo  Copy it to your phone and open it to install
echo  (allow "Install unknown apps" for your file manager once).
echo ============================================================
pause
exit /b 0

:fail
echo.
echo [!] The build stopped at the step above. Copy the red error text and send it to me.
pause
exit /b 1

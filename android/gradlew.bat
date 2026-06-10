@ECHO OFF
SETLOCAL EnableExtensions
SET "APP_HOME=%~dp0."
SET "VERSION=8.9"
SET "DIST_NAME=gradle-%VERSION%-bin.zip"
SET "DIST_URL=https://services.gradle.org/distributions/%DIST_NAME%"
SET "DIST_SHA256=d725d707bfabd4dfdc958c624003b3c80accc03f7037b5122c4b1d0ef15cecab"
IF DEFINED GRADLE_USER_HOME (
  SET "CACHE_DIR=%GRADLE_USER_HOME%\reader-bootstrap"
) ELSE (
  SET "CACHE_DIR=%USERPROFILE%\.gradle\reader-bootstrap"
)
SET "ZIP_PATH=%CACHE_DIR%\%DIST_NAME%"
SET "GRADLE_HOME=%CACHE_DIR%\gradle-%VERSION%"
SET "GRADLE_BIN=%GRADLE_HOME%\bin\gradle.bat"

IF EXIST "%GRADLE_BIN%" GOTO run
IF NOT EXIST "%CACHE_DIR%" MKDIR "%CACHE_DIR%"
IF NOT EXIST "%ZIP_PATH%" powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -UseBasicParsing -Uri '%DIST_URL%' -OutFile '%ZIP_PATH%'"
IF ERRORLEVEL 1 EXIT /B 1
FOR /F %%H IN ('powershell -NoProfile -ExecutionPolicy Bypass -Command "(Get-FileHash -Algorithm SHA256 '%ZIP_PATH%').Hash.ToLowerInvariant()"') DO SET "ACTUAL_SHA256=%%H"
IF /I NOT "%ACTUAL_SHA256%"=="%DIST_SHA256%" (
  ECHO Gradle distribution checksum mismatch. 1>&2
  EXIT /B 1
)
IF EXIST "%GRADLE_HOME%" RMDIR /S /Q "%GRADLE_HOME%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Force -Path '%ZIP_PATH%' -DestinationPath '%CACHE_DIR%'"
IF ERRORLEVEL 1 EXIT /B 1

:run
PUSHD "%APP_HOME%"
IF ERRORLEVEL 1 EXIT /B 1
CALL "%GRADLE_BIN%" %*
SET "GRADLE_EXIT=%ERRORLEVEL%"
POPD
EXIT /B %GRADLE_EXIT%

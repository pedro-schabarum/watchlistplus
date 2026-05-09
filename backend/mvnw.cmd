@echo off
setlocal

set "PROJECT_DIR=%~dp0"
set "WRAPPER_PROPERTIES=%PROJECT_DIR%.mvn\wrapper\maven-wrapper.properties"

if not exist "%WRAPPER_PROPERTIES%" (
  echo Maven Wrapper properties not found: %WRAPPER_PROPERTIES%
  exit /b 1
)

for /f "tokens=1,* delims==" %%A in ('findstr /b "distributionUrl=" "%WRAPPER_PROPERTIES%"') do set "DISTRIBUTION_URL=%%B"

if "%DISTRIBUTION_URL%"=="" (
  echo distributionUrl not found in %WRAPPER_PROPERTIES%
  exit /b 1
)

if "%MAVEN_USER_HOME%"=="" (
  set "MAVEN_USER_HOME=%USERPROFILE%\.m2"
)

set "MAVEN_VERSION=3.9.11"
set "MAVEN_HOME=%MAVEN_USER_HOME%\wrapper\dists\apache-maven-%MAVEN_VERSION%"
set "MAVEN_CMD=%MAVEN_HOME%\bin\mvn.cmd"

if not exist "%MAVEN_CMD%" (
  echo Downloading Apache Maven %MAVEN_VERSION%...
  powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference='Stop';" ^
    "$url='%DISTRIBUTION_URL%';" ^
    "$zip=Join-Path $env:TEMP 'apache-maven-%MAVEN_VERSION%-bin.zip';" ^
    "$dest='%MAVEN_USER_HOME%\wrapper\dists';" ^
    "New-Item -ItemType Directory -Force -Path $dest | Out-Null;" ^
    "Invoke-WebRequest -Uri $url -OutFile $zip;" ^
    "Expand-Archive -Path $zip -DestinationPath $dest -Force;"
  if errorlevel 1 exit /b 1
)

cd /d "%PROJECT_DIR%"
"%MAVEN_CMD%" %*
endlocal

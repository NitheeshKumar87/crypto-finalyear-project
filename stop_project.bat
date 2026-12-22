@echo off
title CryptoCurrency Project Stopper
set "BASE_DIR=%~dp0"
set "JAVA_HOME=C:\Program Files\Java\jdk-21"
set "JRE_HOME=%JAVA_HOME%"
set "CATALINA_HOME=%BASE_DIR%runtime\apache-tomcat-9.0.125"
set "CATALINA_BASE=%CATALINA_HOME%"
set "MARIA_DIR=%BASE_DIR%runtime\mariadb-10.11.20-winx64"

echo Stopping Apache Tomcat 9.0.125 ...
call "%CATALINA_HOME%\bin\shutdown.bat" >nul 2>&1

echo Stopping portable MariaDB (port 3307) ...
"%MARIA_DIR%\bin\mariadb-admin.exe" -u root -padmin -h 127.0.0.1 -P 3307 shutdown >nul 2>&1

echo Stopping Ganache (port 7545) ...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":7545 " ^| findstr "LISTENING"') do (
    taskkill /PID %%a /F >nul 2>&1
)

echo Done. All CryptoCurrency services stopped.
timeout /t 2 /nobreak >nul


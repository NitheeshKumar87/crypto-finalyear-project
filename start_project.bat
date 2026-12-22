@echo off
title CryptoCurrency Project Launcher
set "BASE_DIR=%~dp0"
set "JAVA_HOME=C:\Program Files\Java\jdk-21"
set "JRE_HOME=%JAVA_HOME%"
set "CATALINA_HOME=%BASE_DIR%runtime\apache-tomcat-9.0.125"
set "CATALINA_BASE=%CATALINA_HOME%"
set "MARIA_DIR=%BASE_DIR%runtime\mariadb-10.11.20-winx64"
set "MARIA_INI=%BASE_DIR%runtime\mariadb-data\my.ini"
set "GANACHE_CMD=%BASE_DIR%runtime\ganache\node_modules\.bin\ganache.cmd"
set "DB_PORT=3307"
set "DB_USER=root"
set "DB_PASSWORD=admin"

echo ========================================================
echo   Starting CryptoCurrency Project Stack
echo ========================================================

:: 1. Start portable MariaDB on port 3307 if not already running
netstat -ano | findstr ":3307 " | findstr "LISTENING" >nul
if errorlevel 1 (
    echo [1/3] Starting portable MariaDB on 127.0.0.1:3307 ...
    start "MariaDB (CryptoCurrency)" /min "%MARIA_DIR%\bin\mariadbd.exe" --defaults-file="%MARIA_INI%" --console
    timeout /t 3 /nobreak >nul
) else (
    echo [1/3] MariaDB is already running on port 3307.
)

:: 2. Start Ganache local Ethereum RPC on port 7545 if not already running
netstat -ano | findstr ":7545 " | findstr "LISTENING" >nul
if errorlevel 1 (
    echo [2/3] Starting Ganache on 127.0.0.1:7545 (Chain ID 1337) ...
    start "Ganache (CryptoCurrency)" /min cmd /c ""%GANACHE_CMD%" --server.host 127.0.0.1 --server.port 7545 --chain.chainId 1337 --chain.networkId 5777 --wallet.deterministic"
    timeout /t 3 /nobreak >nul
) else (
    echo [2/3] Ganache is already running on port 7545.
)

:: 3. Start Apache Tomcat 9.0.125 on port 8080 if not already running
netstat -ano | findstr ":8080 " | findstr "LISTENING" >nul
if errorlevel 1 (
    echo [3/3] Starting Apache Tomcat 9.0.125 on http://localhost:8080 ...
    call "%CATALINA_HOME%\bin\startup.bat"
    timeout /t 6 /nobreak >nul
) else (
    echo [3/3] Tomcat is already running on port 8080.
)

echo.
echo All services started!
echo   App URL:     http://localhost:8080/CryptoCurrency/
echo   Admin Login: http://localhost:8080/CryptoCurrency/Admin_Log.jsp  (Admin / Admin)
echo   Ganache RPC: http://127.0.0.1:7545  (Chain ID: 1337)
echo   Database:    127.0.0.1:3307 / blockchain_transaction  (root / admin)
echo.
start "" "http://localhost:8080/CryptoCurrency/"
pause


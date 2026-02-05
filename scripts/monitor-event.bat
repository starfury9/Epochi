@echo off
REM Windows batch script to monitor event execution

echo 🔍 Monitoring Epochi Event Execution...
echo ==========================================
echo.

echo 1️⃣ Checking backend...
curl -s http://localhost:3001/health >nul 2>&1
if %errorlevel% equ 0 (
    echo    ✅ Backend is running
) else (
    echo    ❌ Backend not responding. Make sure it's running on port 3001
    pause
    exit /b 1
)

echo.
echo 2️⃣ Checking agent status...
curl -s http://localhost:3001/api/agent/status | findstr "isRunning" >nul
if %errorlevel% equ 0 (
    echo    ✅ Agent is running
) else (
    echo    ⚠️  Agent not running. Starting it...
    curl -s -X POST http://localhost:3001/api/agent/start >nul 2>&1
    timeout /t 2 >nul
    echo    ✅ Agent started
)

echo.
echo 3️⃣ Checking transaction queue...
curl -s http://localhost:3001/api/agent/queue

echo.
echo 4️⃣ Checking pending transactions...
curl -s http://localhost:3001/api/transactions/pending/primary

echo.
echo ==========================================
echo ⏰ Your event is scheduled for 9:25 PM - 9:28 PM
echo.
echo 💡 Watch the backend terminal for execution logs
echo 💡 Check frontend: http://localhost:3000
echo.
pause









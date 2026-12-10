@echo off
set ROOT=C:\Users\Tonson\SmartGreenhouse
set PATH=C:\src\flutter\bin;%PATH%

echo Starting Smart Greenhouse mock API on port 8000...
start "GreenhouseMockAPI" /min python "%ROOT%\mock_server\mock_server.py"

echo Starting dashboard on port 8080...
start "GreenhouseWebApp" /min python -m http.server 8080 --bind 127.0.0.1 --directory "%ROOT%\flutter\smart_greenhouse\build\web"

timeout /t 3 >nul
start "" http://localhost:8080

echo.
echo Dashboard : http://localhost:8080
echo Mock API  : http://localhost:8000/api/status
echo.
echo To use the real Arduino later:
echo   flutter run --dart-define=GREENHOUSE_URL=http://<ARDUINO_IP>
pause

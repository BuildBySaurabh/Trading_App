@echo off
REM One-time setup: generates the platform folders, then fetches packages.
cd /d "%~dp0"
call flutter create --platforms=android,web,windows --org com.example --project-name trading_app .
if errorlevel 1 exit /b 1
call flutter pub get
if errorlevel 1 exit /b 1
echo.
echo Setup complete. Start the app with: flutter run

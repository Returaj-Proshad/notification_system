@echo off
echo Killing stuck Java/Gradle processes...
taskkill /F /IM java.exe >nul 2>&1
taskkill /F /IM gradle.exe >nul 2>&1
taskkill /F /IM adb.exe >nul 2>&1

echo Deleting build folder...
rmdir /s /q build

echo Running Flutter clean and pub get...
flutter clean
flutter pub get

echo Done! You can now run flutter run
pause

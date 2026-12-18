@echo off
echo === Build APK RAFIN (rilis) ===
echo Tutup Chrome dan aplikasi berat lain dulu supaya RAM cukup.
echo.
call flutter clean
call flutter pub get
call flutter build apk --release
if errorlevel 1 (
  echo.
  echo BUILD GAGAL. Kirim pesan error paling atas ke Claude.
  pause
  exit /b 1
)
echo.
echo SELESAI: build\app\outputs\flutter-apk\app-release.apk
explorer build\app\outputs\flutter-apk
pause

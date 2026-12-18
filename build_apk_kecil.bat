@echo off
echo APK kecil khusus HP modern (arm64). Hasil: app-arm64-v8a-release.apk
call flutter clean
call flutter pub get
call flutter build apk --release --split-per-abi
explorer build\app\outputs\flutter-apk
pause

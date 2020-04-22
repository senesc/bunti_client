@echo off
code -w -r .\pubspec.yaml
code -w -r .\changelog.txt
flutter build apk --release
firebase appdistribution:distribute --app 1:639193783383:android:34cc659e6d90d90db01712 --groups cricket --release-notes-file .\changelog.txt .\build\app\outputs\apk\release\app-release.apk
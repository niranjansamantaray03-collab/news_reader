# One-time setup for Windows. Run from the project folder:
#   powershell -ExecutionPolicy Bypass -File setup.ps1
$ErrorActionPreference = 'Stop'

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host 'Flutter not found on PATH. Install it first: https://docs.flutter.dev/get-started/install' -ForegroundColor Red
  exit 1
}

# 1. Back up our sources (flutter create must not overwrite them)
$backup = Join-Path $env:TEMP 'news_reader_src_backup'
if (Test-Path $backup) { Remove-Item $backup -Recurse -Force }
New-Item -ItemType Directory $backup | Out-Null
Copy-Item lib, test, pubspec.yaml, analysis_options.yaml -Destination $backup -Recurse -Force

# 2. Generate android/ and ios/ platform folders
flutter create . --project-name news_reader --org com.niranjan --platforms=android,ios

# 3. Restore our sources
Remove-Item lib, test -Recurse -Force
Copy-Item (Join-Path $backup 'lib') . -Recurse -Force
Copy-Item (Join-Path $backup 'test') . -Recurse -Force
Copy-Item (Join-Path $backup 'pubspec.yaml') . -Force
Copy-Item (Join-Path $backup 'analysis_options.yaml') . -Force

# 4. Add INTERNET permission (required for RELEASE builds / the APK)
$manifest = 'android\app\src\main\AndroidManifest.xml'
$text = Get-Content $manifest -Raw
if ($text -notmatch 'android.permission.INTERNET') {
  $perm = '<uses-permission android:name="android.permission.INTERNET"/>'
  $text = $text -replace '<application', ($perm + "`n    <application")
  Set-Content $manifest $text -NoNewline
  Write-Host 'Added INTERNET permission to AndroidManifest.xml' -ForegroundColor Green
}

# 5. Dependencies + code generation (freezed / json_serializable)
flutter pub get
dart run build_runner build --delete-conflicting-outputs

Write-Host ''
Write-Host 'Setup complete. Run the app with: flutter run' -ForegroundColor Green

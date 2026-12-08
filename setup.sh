#!/usr/bin/env bash
# One-time setup for macOS/Linux: bash setup.sh
set -e
command -v flutter >/dev/null || { echo "Flutter not found on PATH"; exit 1; }

BACKUP=$(mktemp -d)
cp -R lib test pubspec.yaml analysis_options.yaml "$BACKUP"/

flutter create . --project-name news_reader --org com.niranjan --platforms=android,ios

rm -rf lib test
cp -R "$BACKUP"/lib "$BACKUP"/test .
cp "$BACKUP"/pubspec.yaml "$BACKUP"/analysis_options.yaml .

MANIFEST=android/app/src/main/AndroidManifest.xml
grep -q "android.permission.INTERNET" "$MANIFEST" || \
  perl -0pi -e 's/<application/<uses-permission android:name="android.permission.INTERNET"\/>\n    <application/' "$MANIFEST"

flutter pub get
dart run build_runner build --delete-conflicting-outputs
echo "Setup complete. Run the app with: flutter run"

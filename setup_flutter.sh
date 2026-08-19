#!/bin/sh
set -e
flutter create --platforms=android,ios .
flutter pub get
echo "Project ready. Use: flutter run"

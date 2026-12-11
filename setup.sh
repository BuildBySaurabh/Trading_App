#!/usr/bin/env sh
# One-time setup: generates the platform folders, then fetches packages.
set -e
cd "$(dirname "$0")"
flutter create --platforms=android,web --org com.example --project-name trading_app .
flutter pub get
echo "Setup complete. Start the app with: flutter run"

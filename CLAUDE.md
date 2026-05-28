# SuryaView India — Flutter Android App

## Companion repos
- .NET API: https://github.com/SonuKanna7789/SuryaView.API
- Live API: https://suryaview-api-1.onrender.com/api/v1

## What this is
Free Android APK for Tier-2 Telangana homeowners to:
- Register/login with phone number
- Upload roof photo and get solar estimate
- Browse verified local installers
- Book installer and track progress
- Chat with installer in real-time

## Stack
- Flutter 3.x + Dart
- Android APK (free, no iOS for now)
- Primary language: Telugu with English fallback
- Connects to .NET 10 REST API + SignalR chat

## API base URL
const String baseUrl = 'https://suryaview-api-1.onrender.com/api/v1';

## Key screens
- SplashScreen
- RegisterScreen / LoginScreen
- HomeScreen / Dashboard
- RoofScanScreen (photo upload)
- EstimateScreen (cost + ROI + 3 tiers)
- InstallersScreen (browse + filter by city)
- InstallerDetailScreen (WhatsApp + book)
- LeadTrackingScreen (milestones)
- ChatScreen (SignalR real-time)

## Auth
- JWT token stored in flutter_secure_storage
- Token sent as Bearer in every API call header
- Auto-logout on 401 response

## Folder structure
lib/
├── main.dart
├── theme/app_theme.dart     ← colors, fonts, styling
├── services/api_service.dart ← all HTTP calls
├── screens/                 ← one file per screen
├── widgets/                 ← reusable components
└── models/                  ← data classes

## Coding rules
- Use dio for HTTP calls
- Use provider or riverpod for state management
- Keep all API base URL in one constants file
- Never hardcode strings — use constants
- All amounts in Indian Rupees (₹)

## Running locally
flutter pub get
flutter run
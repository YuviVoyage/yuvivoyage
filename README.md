# YuviVoyage Flutter App v7.0

A production-ready Flutter travel companion app for Android + iOS.

---

## 🚀 Quick Setup

### 1. Prerequisites
- Flutter SDK ≥ 3.3.0
- Dart ≥ 3.3.0
- Android Studio / Xcode
- Firebase project: `yuviyoyage`

### 2. Place Firebase config files
```
android/app/google-services.json       ← (already configured)
ios/Runner/GoogleService-Info.plist    ← (already configured)
```

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Run
```bash
# Android
flutter run

# iOS
cd ios && pod install && cd ..
flutter run

# Web
flutter run -d chrome
```

---

## 📁 Project Structure

```
lib/
├── main.dart                    ← App entry point
├── core/
│   ├── theme/app_theme.dart     ← Colors, fonts, light/dark
│   └── constants/app_constants.dart  ← All constants & static data
├── models/
│   └── models.dart              ← All Firestore data models
├── services/
│   ├── firebase_service.dart    ← All Firestore CRUD + Storage
│   ├── auth_service.dart        ← PIN hashing (SHA-256 + salt)
│   └── local_storage_service.dart ← SharedPrefs (theme, cache)
├── providers/
│   └── app_provider.dart        ← All ChangeNotifier providers
├── screens/
│   ├── splash/                  ← Animated splash
│   ├── auth/pin_screen.dart     ← 4-digit PIN + Face ID/Fingerprint + OTP reset
│   ├── home/home_screen.dart    ← Dashboard + bottom nav
│   ├── countries/               ← 197+ countries, region-based filters
│   ├── adventures/              ← Adventures CRUD
│   ├── diary/                   ← Diary with timeline view
│   ├── people/                  ← People Met with clickable socials
│   ├── documents/               ← Docs with upload + preview
│   ├── vault/                   ← Hidden vault grid
│   ├── emergency/               ← SOS + location sharing
│   ├── wallet/                  ← Expenses + charts
│   ├── planner/                 ← Day planner with time slots
│   ├── profile/                 ← Profile + theme selector
│   └── trip/                    ← Current trip hub
├── widgets/common/app_widgets.dart ← Shared UI components
└── routes/app_routes.dart       ← GoRouter navigation
```

---

## 🔥 Firebase Setup

### Firestore Collections
```
users/          → Profile, settings, current trip, budget
countries/      → Visited/planned status per country  
diary/          → Journal entries
adventures/     → Trip adventures
people/         → People met
documents/      → Passports, visas, docs
expenses/       → Travel expenses
planner/        → Day-by-day plans
vault/          → Hidden content
emergency/      → Emergency contacts
wonders/        → 7 Wonders checklist
```

### Deploy Security Rules
```bash
firebase deploy --only firestore:rules
```

### Enable Authentication
In Firebase Console → Authentication → Sign-in method:
- Enable **Anonymous** (used for instant login without email)

### Enable Storage
Firebase Console → Storage → Get started (us-central1)

---

## 🔐 Security

- **PIN**: SHA-256 hashed with app-specific salt → stored in `FlutterSecureStorage`
- **Biometric**: Uses `local_auth` package (Face ID / Fingerprint)
- **OTP Reset**: Email-based OTP flow (mock in dev, wire to Firebase Email in prod)
- **Firestore rules**: Every collection enforces `userId == request.auth.uid`
- **Storage rules**: Files stored under `userId/` prefix

---

## 📱 Features

| Feature | Status |
|---------|--------|
| 4-digit PIN lock | ✅ |
| Face ID / Fingerprint | ✅ |
| OTP PIN reset | ✅ |
| 197+ countries (alphabetical, region-based) | ✅ |
| Add custom countries (permanent) | ✅ |
| Diary with timeline view | ✅ |
| Adventures CRUD | ✅ |
| People Met (9 social platforms, clickable links) | ✅ |
| Documents with upload + view + download | ✅ |
| Hidden Vault (grid, photo/video/file) | ✅ |
| Emergency SOS + location sharing | ✅ |
| Travel Wallet + charts | ✅ |
| Journey Planner (time-slot grouped) | ✅ |
| 7 Wonders tracker | ✅ |
| Profile + theme (system/light/dark) | ✅ |
| Trip Hub | ✅ |
| Real-time Firestore sync | ✅ |
| Firebase Storage for files | ✅ |
| Gradient FAB on all screens | ✅ |
| Smooth animations + haptics | ✅ |

---

## 🎨 Design

- **Font**: Nunito (400/600/700/800/900)
- **Primary**: #FF8C00 (orange gradient → #FF5500)
- **Theme**: system / light / dark (stored in SharedPrefs)
- **Cards**: 18px radius, soft shadow
- **FAB**: Gradient circle, bottom-right, 90px above nav bar

---

## 📦 Key Dependencies

| Package | Use |
|---------|-----|
| `firebase_core` + `cloud_firestore` + `firebase_auth` + `firebase_storage` | Firebase |
| `provider` | State management |
| `go_router` | Navigation |
| `flutter_secure_storage` | PIN hash storage |
| `crypto` | SHA-256 PIN hashing |
| `local_auth` | Biometrics |
| `image_picker` | Gallery/camera |
| `file_picker` | PDF/file selection |
| `geolocator` | Location for SOS |
| `share_plus` | Location sharing |
| `url_launcher` | Social deep links, tel: |
| `fl_chart` | Wallet analytics charts |
| `google_fonts` | Nunito font |

---

## 🏗️ Android Notes

Place `google-services.json` in `android/app/`

Min SDK: 23 (Android 6.0+)

---

## 🍎 iOS Notes

Place `GoogleService-Info.plist` in `ios/Runner/`

Add to `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Used for profile photos and gear photos</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Used to select photos for diary, profile, and gear</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Used for SOS emergency location sharing</string>
<key>NSFaceIDUsageDescription</key>
<string>Used to unlock YuviVoyage with Face ID</string>
```

Run `pod install` in `ios/` directory before building.

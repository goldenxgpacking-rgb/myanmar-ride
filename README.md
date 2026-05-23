# YTS - Yangon Taxi Service 🚕

A full-featured taxi-hailing mobile app for Yangon, Myanmar. Built with Flutter.

**Version:** 1.1.0 | **Platform:** Android (iOS coming soon)

---

## ✅ What's New in v1.1.0

- 🚗 **4 vehicle types**: Moto, Car, SUV, Van
- 🌙 **Dark Mode**: Full dark theme support
- 🔄 **Persistent login**: Stay logged in across app restarts
- 🌍 **Bilingual**: English + Burmese (မြန်မာစာ) UI
- 📱 **Splash Screen**: Animated logo launch screen
- 🔐 **Security hardened**: Network security config, HTTPS enforcement

---

## 🚀 Quick Start

### 1. Prerequisites

- Flutter SDK 3.11+
- Android SDK
- Java 17+
- Google Maps API Key

### 2. Install Dependencies

```bash
cd D:\myanmar-ride
flutter pub get
```

### 3. Configure Google Maps API Key ⚠️ REQUIRED

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable **Maps SDK for Android**
4. Create **API Credentials** (API Key)
5. Open `android/app/src/main/AndroidManifest.xml`
6. Replace the API key value:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_GOOGLE_MAPS_API_KEY" />
```

> ⚠️ **Important**: Never commit your real API key to git. Use environment variables or a secrets plugin in production.

### 4. Build Debug APK

```bash
cd D:\myanmar-ride
flutter build apk --debug
```

APK output: `build/app/outputs/flutter-apk/app-debug.apk`

### 5. Install on Device

```bash
flutter install
# or
adb install build/app/outputs/flutter-apk/app-debug.apk
```

---

## 📱 App Features

### Rider App
| Feature | Status |
|---------|--------|
| Phone + OTP login | ✅ |
| Persistent login | ✅ |
| Book ride (Moto/Car/SUV/Van) | ✅ |
| Real-time driver tracking | ✅ |
| Trip history | ✅ |
| Driver rating | ✅ |
| Profile management | ✅ |
| Dark mode | ✅ |
| Burmese language | ✅ |
| SOS emergency | ✅ |

### Driver App
| Feature | Status |
|---------|--------|
| Online/offline toggle | ✅ |
| Accept/decline rides | ✅ |
| Earnings dashboard | ✅ |
| Driver profile | ✅ |

---

## 🔑 Configuration Checklist

Before releasing to production:

- [ ] Replace demo Google Maps API key with production key
- [ ] Enable Maps SDK for iOS (if adding iOS support)
- [ ] Set up real SMS OTP provider (Twilio, MSG91, etc.)
- [ ] Configure real backend API endpoints
- [ ] Set up Firebase Cloud Messaging for push notifications
- [ ] Add payment gateway (Wave Pay, KBZ Pay integration)
- [ ] Configure app signing keys for release build
- [ ] Update app icon and splash screen
- [ ] Add privacy policy and terms of service URLs

---

## 📁 Project Structure

```
myanmar-ride/
├── lib/
│   ├── main.dart              # App entry + splash + routing
│   ├── models/                # Data models (Ride, User, Driver, etc.)
│   ├── providers/             # State management (Provider)
│   ├── screens/               # UI screens
│   │   ├── home_screen.dart   # Main map + booking
│   │   ├── login_screen.dart  # Phone OTP login
│   │   ├── profile_screen.dart
│   │   ├── trip_history_screen.dart
│   │   └── driver/            # Driver-side screens
│   └── theme/
│       └── app_theme.dart     # Light + Dark theme
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml # Maps API key config
└── pubspec.yaml
```

---

## 🛠️ Troubleshooting

### Google Maps shows grey tiles
→ API key is missing or invalid. Check `AndroidManifest.xml`.

### Location not working
→ Grant location permission in app settings + device settings.

### Build fails with dependency error
```bash
flutter pub cache repair
flutter clean
flutter pub get
flutter build apk
```

### geolocator permission error
→ Add to `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

---

## 📄 License

MIT License - Free to use for personal/commercial projects.

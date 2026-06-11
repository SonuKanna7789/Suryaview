# ☀️ SuryaView India

> **Solar savings made simple.** Snap a photo of your roof, get an instant solar estimate, and book a verified local installer — all in one free Android app.

SuryaView is a free Android app built for **Tier-2 Telangana homeowners** who want to switch to rooftop solar but don't know where to start. Point your camera at your roof, and the app estimates your system size, savings, government subsidy, and payback period — then connects you with verified installers near you.

Built **Telugu-first** with English fallback, so it feels at home for every family.

---

## 📱 Screens

| Splash | Login | Home |
|:---:|:---:|:---:|
| ![Splash](screenshots/splash.png) | ![Login](screenshots/login.png) | ![Home](screenshots/home.png) |

| Roof Scan | Estimate | Installers |
|:---:|:---:|:---:|
| ![Roof Scan](screenshots/scan.png) | ![Estimate](screenshots/estimate.png) | ![Installers](screenshots/installers.png) |

---

## ✨ What you can do

- 📷 **Scan your roof** — upload a photo, enter roof area and monthly bill, and get an instant estimate
- 💡 **See your savings** — system size, panel count, monthly savings, and payback period at a glance
- 🏛️ **Know your subsidy** — automatic **PM Surya Ghar (Muft Bijli Yojana)** subsidy deducted from every package
- 📦 **Compare packages** — three tiers (Saver / Smart / Shield) with a *Recommended* pick
- 🤝 **Find installers** — browse verified local solar partners, filter by city
- 💬 **Book & chat** — book an installer, track milestones, and chat in real time
- 🌐 **Telugu + English** — toggle language anytime (తెలుగు / EN)

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **App** | Flutter 3.x + Dart → Android APK (free, no iOS for now) |
| **HTTP** | `dio` |
| **Auth** | JWT in `flutter_secure_storage`, Bearer token on every call, auto-logout on 401 |
| **Photos** | `image_picker` |
| **Deep links** | `url_launcher` (WhatsApp / dialer) |
| **AI visualisation** | OpenAI / DALL·E roof render |
| **Backend** | .NET 10 REST API + SignalR chat |
| **Hosting** | Render |

### Companion backend
- **API repo:** https://github.com/SonuKanna7789/SuryaView.API
- **Live API:** https://suryaview-api-1.onrender.com/api/v1

---

## 📂 Project structure

```
lib/
├── main.dart                  ← app entry, routes, theme
├── core/
│   ├── api_service.dart       ← all HTTP calls + token handling
│   ├── auth_service.dart      ← register / login / session
│   └── openai_service.dart    ← AI roof visualisation
└── screens/
    ├── splash_screen.dart
    ├── auth/                  ← login, register
    ├── home/                  ← dashboard
    ├── scan/                  ← roof scan + estimate
    ├── installers/            ← list + detail (WhatsApp, book)
    └── leads/                 ← booking / milestone tracking
```

---

## 🔐 Auth flow

1. Register / log in with **phone number + password**
2. API returns a **JWT**, stored in `flutter_secure_storage`
3. Token is sent as `Bearer` on every request
4. A `401` response triggers **auto-logout** back to the login screen

---

## 🚀 Running locally

```bash
flutter pub get
flutter run
```

The API base URL lives in one place:

```dart
const String baseUrl = 'https://suryaview-api-1.onrender.com/api/v1';
```

> ⚠️ API keys (e.g. OpenAI) are kept out of version control — provide your own in `lib/core/constants.dart` before running the AI roof visualisation.

---

## 🎨 Design language

- **Palette:** deep navy `#0B1F3A`, saffron `#FF9933`, India green `#138808`, gold `#FFB300`
- **Money:** all amounts in Indian Rupees (₹)
- **Audience-first:** big tap targets, plain-language copy, Telugu primary

---

*Built for the rooftops of Telangana. 🇮🇳*

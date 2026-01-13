# Life OS - All-in-One Daily Utility App

> **Offline-first, modular, premium utility app that replaces 5-10 apps**

## 🎯 Project Overview

Life OS is a production-grade Flutter application built with Clean Architecture principles, designed to be a gold-mine daily utility app following strict UX/UI guidelines.

### Core Philosophy
- **Offline-first**: Everything works without internet
- **Modular**: Users can enable/disable feature modules
- **Event-driven**: Smart sync engine when online
- **Privacy-first**: Local data, optional cloud sync
- **Premium feel**: Minimal, calm UI even when free

---

## 🏗️ Clean Architecture Structure

```
lib/
├── core/                          # Shared across all features
│   ├── constants/                 # App-wide constants
│   │   └── app_constants.dart     # Feature toggles, keys, configs
│   ├── theme/                     # UI theme system
│   │   └── app_theme.dart         # Colors, typography, spacing
│   ├── errors/                    # Error handling
│   │   ├── failures.dart          # Business logic failures
│   │   └── exceptions.dart        # Data layer exceptions
│   ├── network/                   # Network utilities
│   │   └── network_info.dart      # Connectivity status
│   ├── storage/                   # Local storage (Isar setup)
│   ├── utils/                     # Utility functions
│   │   └── logger.dart            # Debug logging
│   └── widgets/                   # Reusable UI components
│
├── features/                      # Feature modules (Clean Architecture)
│   ├── expenses/                  # 💸 Expense tracking & splitting
│   │   ├── data/
│   │   │   ├── datasources/       # Isar DB + API clients
│   │   │   ├── models/            # Data models
│   │   │   └── repositories/      # Repository implementations
│   │   ├── domain/
│   │   │   ├── entities/          # Business objects
│   │   │   ├── repositories/      # Repository interfaces
│   │   │   └── usecases/          # Business logic
│   │   └── presentation/
│   │       ├── pages/             # UI screens
│   │       ├── widgets/           # Feature-specific widgets
│   │       └── providers/         # Riverpod state management
│   │
│   ├── tasks/                     # ✅ To-do & habit tracker
│   ├── notes/                     # 📝 Quick notes + voice notes
│   ├── reminders/                 # ⏰ Time & location reminders
│   ├── vault/                     # 🔒 Secure document storage
│   ├── utilities/                 # 🧰 QR, PDF, etc.
│   ├── ai_assistant/              # 🤖 AI helper (optional)
│   │
│   ├── home/                      # 🏠 Life OS Dashboard (Main screen)
│   │   └── presentation/
│   ├── insights/                  # 📊 Analytics & insights
│   │   └── presentation/
│   └── profile/                   # 👤 Settings & modules
│       └── presentation/
│
└── main.dart                      # App entry point

```

---

## 📱 Navigation Structure

**Bottom Navigation (4 items max - UX requirement)**

1. **Home** - Life OS Dashboard
   - Today's overview
   - Quick actions
   - Upcoming reminders

2. **Utilities** - Modular grid
   - 2-column grid of features
   - Enable/disable modules
   - Clean card design

3. **Insights** - Premium analytics
   - Spending summary
   - Task completion
   - Habit streaks

4. **Profile** - Settings & privacy
   - Account (optional login)
   - Module toggles
   - Privacy center
   - Data export

---

## 🎨 Design System (Strictly Followed)

### Colors
```dart
Background:    #F9FAFB (Off-white)
Surface:       #FFFFFF (White cards)
Text Primary:  #111827 (Almost black)
Text Secondary:#6B7280 (Gray)
Accent:        #2563EB (Blue - SINGLE accent color)
Error:         #DC2626
Success:       #059669
Warning:       #F59E0B
```

### Spacing (8px grid)
- XS: 4px
- SM: 8px
- MD: 16px
- LG: 24px
- XL: 32px
- 2XL: 48px

### Border Radius
- SM: 8px
- MD: 12px (default for cards)
- LG: 16px
- XL: 24px

### Typography
- Display Large: 32px, Bold
- Display Medium: 28px, Semibold
- Title Large: 20px, Semibold
- Body Large: 16px, Regular
- Body Small: 12px, Regular

---

## 🛠️ Tech Stack (Free Tier)

### Frontend
- **Flutter** - Single codebase (Android + iOS)
- **Riverpod** - State management
- **Clean Architecture** - Scalable structure

### Local Storage (Offline-first)
- **Isar** - Fast NoSQL database (encrypted)
- **Shared Preferences** - Small configs
- **Secure Storage** - Passwords, tokens

### Backend (Free Services)
- **Supabase** - Auth, PostgreSQL, Storage
- **Firebase Cloud Messaging** - Push notifications
- **Firebase Analytics** - Usage tracking

### AI (Optional)
- **OpenAI free tier** - Smart insights
- **Local models** - Offline AI (future)

### Other
- **Connectivity Plus** - Network status
- **Permission Handler** - Contextual permissions
- **Google ML Kit** - OCR for bill scanning
- **Workmanager** - Background tasks

---

## 📦 Feature Modules

### Must-Have (Daily Touch)
✅ **Expenses** - Split bills, track spending, settlements  
✅ **Tasks** - Smart to-do, reminders, planner  
✅ **Notes** - Quick notes, voice-to-text  
✅ **Vault** - Secure docs (Aadhaar, PAN, etc.)  
✅ **Reminders** - Time + location based  

### High-Value (Retention)
🟡 **Utilities** - QR scanner, PDF tools  
🟡 **Insights** - Spending analysis, habit tracking  
🟡 **Weather** - Daily info & alerts  

### Power Features (Differentiator)
🔵 **AI Assistant** - Natural language commands  
🔵 **Habit Tracker** - Streak maintenance  
🔵 **Bill Scanner** - OCR for receipts  

---

## 🔐 Privacy & Permissions

### Philosophy
❌ Never ask permissions at launch  
❌ Never block features if permission denied  
✅ Ask only when feature is used  
✅ Explain WHY in plain English  
✅ Allow graceful degradation  

### Permission Usage
| Feature | Permissions | When Asked |
|---------|-------------|------------|
| Notes | Storage, Mic | On voice note |
| Vault | Storage, Biometric | On first doc save |
| Reminders | Notifications | On first reminder |
| Location Reminders | Location | On location setup |
| Bill Scanner | Camera | On scan tap |

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.38.5+
- Dart 3.10.4+

### Installation

1. **Clone & Install**
```bash
flutter pub get
```

2. **Run Code Generation**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. **Run App**
```bash
flutter run
```

---

## 🧪 Testing Strategy

| Type | Tool | Purpose |
|------|------|---------|
| Unit | Dart Test | Business logic |
| Widget | Flutter Test | UI components |
| Integration | Flutter Driver | E2E flows |

---

## 📂 Current Implementation Status

### ✅ Completed
- [x] Project structure (Clean Architecture)
- [x] Core theme system (UX-compliant)
- [x] Bottom navigation (4 items)
- [x] Home page (Life OS Dashboard)
- [x] Utilities page (Modular grid)
- [x] Insights page (Analytics)
- [x] Profile page (Settings)
- [x] Error handling foundation
- [x] Logger utility
- [x] Network info

### 🚧 Next Steps
- [ ] Isar database setup
- [ ] First feature module (Expenses)
- [ ] Riverpod providers
- [ ] Sync engine
- [ ] Firebase integration
- [ ] Biometric auth

---

## 🎯 Development Guidelines

1. **ALWAYS read MUST FOLLOW folder** before implementing features
2. **Follow Clean Architecture** - Keep layers separated
3. **Offline-first** - Local DB → Sync → Backend
4. **Minimal UI** - Calm, spacious, premium feel
5. **Progressive permissions** - Ask contextually
6. **Modular** - Features can be toggled on/off

---

## 📝 License

Private project - Not for redistribution

---

## 👨‍💻 Developer Notes

This project strictly follows the architecture and UX requirements defined in the `MUST FOLLOW` folder. Any changes must reference those documents first.

**Key Mental Model:**
```
User Action → Domain Logic → Local DB (instant) → Sync Queue → Backend (when online)
```

This ensures the app feels fast and works offline while maintaining data integrity.

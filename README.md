<div align="center">

# 📱 Presensi Digital — Modern Mobile Attendance App

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase Auth](https://img.shields.io/badge/Firebase_Auth-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Material 3](https://img.shields.io/badge/Material_3-Vibrant_Orange-FF6D00?style=for-the-badge&logo=materialdesign&logoColor=white)](https://m3.material.io)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=for-the-badge)](https://opensource.org/licenses/MIT)

**A clean, reliable, and beautifully crafted mobile attendance solution built with Flutter.**  
*Designed for real-world usability, clean separation of concerns, and effortless backend scalability.*

</div>

---

## 💡 About The Project

**Presensi Digital** started as a capstone mobile engineering project at coding school, but from day one, I built it with **production standards, real-world clients, and technical recruiters in mind**. 

Instead of throwing together a quick prototype that breaks outside of happy paths, I treated this codebase like a real client deliverable:
- **Thoughtful UX:** A warm, modern Material 3 interface (`#FF6D00` Vibrant Orange palette) with real-time live clocks, dynamic time-of-day greetings, and thumb-friendly actions.
- **Fail-Safe Onboarding:** Cloning a repo without Firebase keys usually crashes a Flutter app immediately. Here, unconfigured environments gracefully boot into a guided `ConfigErrorScreen` with step-by-step CLI instructions.
- **Backend-Agnostic Architecture:** Currently powered by a fast, offline-first local storage engine with strict per-user data isolation. However, every data and photo operation sits behind clean service contracts—making it ready to plug straight into **Cloud Firestore**, **Supabase**, or a **custom REST API (Laravel / Herd, Node.js, Go)** without rewriting a single screen.

---

## ✨ Key Features

- 🔐 **Secure Account Authentication** — Powered by Firebase Authentication (Email & Password) with reactive session routing (`AuthWrapper`), input validation, and clean error feedback.
- 📸 **Mandatory Camera Verification** — Both Check-In (*Masuk*) and Check-Out (*Pulang*) require live camera capture. Photos are automatically compressed (JPEG 75% quality) to save device storage and bandwidth.
- ⏱️ **Real-Time Live Clock & Dynamic States** — Live ticking clock with contextual greetings and a clear 3-state daily workflow (*Not Checked In* $\rightarrow$ *Checked In* $\rightarrow$ *Completed with Duration*).
- 🗂️ **Account-Isolated Attendance History** — Chronological attendance logs with automatic working-hour calculations (hours & minutes) and an interactive pinch-to-zoom full-screen `PhotoViewer`.
- 🛡️ **Resilient Edge-Case Handling** — Graceful handling for denied/permanently-denied camera permissions, cancelled photo captures, double-tap prevention, atomic storage rollbacks on write failure, and missing local image files.

---

## 🏗️ Architecture & Engineering Highlights

If you are an **HR / Technical Recruiter** reviewing my code or a **Client** evaluating how this can adapt to your company's workflow, here is how the project is structured under the hood:

1. **Clean Layer Separation (`UI` $\rightarrow$ `Services` $\rightarrow$ `Storage`)**  
   Screens never talk directly to `SharedPreferences` or `FirebaseAuth`. Business rules—like enforcing one check-in per user per calendar day or rolling back in-memory state if disk persistence fails—live strictly in the service layer.
2. **Swappable Photo Storage Interface (`PhotoStorage`)**  
   `HomeScreen` depends on the abstract `PhotoStorage` contract rather than concrete file I/O. Switching from local device storage (`StorageServices`) to AWS S3, Firebase Storage, or a Laravel multipart upload endpoint only requires swapping the implementation.
3. **Custom Reactive Broadcast Streams**  
   `AttendanceService` implements custom broadcast streams that immediately emit cached state upon subscription while keeping multiple listeners (Home & History) in sync in real time—plus automatic lifecycle re-subscription (`WidgetsBindingObserver`) when the app resumes across midnight date changes.
4. **Zero-Dependency Widget & Unit Tests**  
   Core domain models (`AttendanceRecord`, `UserProfile`) and UI dialogs (`LogoutConfirmationDialog`) are decoupled from Firebase so automated tests run fast and deterministically in CI/CD.

---

## 🛠️ Tech Stack

| Category | Technology |
| :--- | :--- |
| **Framework & Language** | Flutter (Stable) • Dart 3 |
| **Design System** | Material 3 • Custom Warm Orange Theme (`#FF6D00`) |
| **Authentication** | `firebase_core` • `firebase_auth` |
| **Local Persistence** | In-Memory Cache + `shared_preferences` • `path_provider` |
| **Media & Hardware** | `image_picker` • `camera` (CameraX) • `flutter_image_compress` • `permission_handler` |
| **Localization** | `intl` (`id_ID` 24-hour formatting) |
| **Testing & Quality** | `flutter_test` • `flutter_lints` (Zero analyzer warnings) |

> **Android Application ID:** `com.example.attendance_app`  
> **Display Name:** `Presensi Digital`

---

## 📂 Project Structure

```text
attendance_app/
├── android/                   # Android platform config (CAMERA permission, namespace, app label)
├── lib/
│   ├── main.dart              # Entry point, locale initialization, Firebase try/catch & M3 theme
│   ├── firebase_options.dart  # Safe stub placeholder (overwritten by FlutterFire CLI)
│   ├── models/
│   │   ├── attendance_record.dart  # Immutable attendance model, duration math & JSON serialization
│   │   └── user_profile.dart       # User profile model & serialization
│   ├── services/
│   │   ├── auth_services.dart      # Firebase Authentication wrapper
│   │   ├── attendance_service.dart # Reactive local store, account isolation & atomic persistence
│   │   ├── firestore_service.dart  # Thin adapter ready for future cloud migration
│   │   ├── storage_services.dart   # PhotoStorage interface & local JPEG compression service
│   │   └── permission_service.dart # OS camera permission workflow handler
│   ├── wrapper/
│   │   └── auth_wrapper.dart       # Reactive auth-state navigator (Login <-> Home)
│   └── screens/
│       ├── config_error/
│       │   └── config_error_screen.dart # Graceful setup guide when Firebase isn't configured yet
│       ├── auth/
│       │   ├── login_screen.dart        # Sign-in screen
│       │   ├── register_screen.dart     # Registration screen with password confirmation
│       │   └── widgets/
│       │       └── auth_text_field.dart # Reusable styled form input
│       ├── home/
│       │   ├── home_screen.dart         # Main dashboard, live clock & check-in/out orchestration
│       │   └── widgets/
│       │       ├── attendance_card.dart # 3-state daily status card
│       │       ├── action_button.dart   # Gradient thumb-friendly Check-In / Check-Out button
│       │       ├── profile_card.dart    # Active user badge card
│       │       ├── camera_button.dart   # Camera permission & capture coordinator
│       │       ├── photo_viewer.dart    # Full-screen interactive zoom viewer with fallbacks
│       │       └── logout_dialog.dart   # Decoupled, testable logout confirmation dialog
│       └── history/
│           ├── history_screen.dart      # Sorted attendance archive with summary counter
│           └── widgets/
│               └── record_card.dart     # Individual history card with photo thumbnails
├── test/
│   ├── models/                # Unit tests for JSON round-trips, date formatting & duration logic
│   └── widgets/               # Widget tests for UI components without Firebase coupling
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites
- **Flutter SDK** (3.x stable or newer)
- **Android Studio** / Android SDK (for Android Emulator or physical Android device)
- **Firebase CLI & FlutterFire CLI** (optional for initial build, required for live Authentication)

### 1. Clone & Install Dependencies
```bash
git clone https://github.com/YOUR_USERNAME/attendance_app.git
cd attendance_app
flutter doctor
flutter pub get
```

### 2. Run Immediately (Even Without Firebase!)
By design, **no Firebase credentials or `google-services.json` are committed to this repository**.  
If you run the app right away:
```bash
flutter devices
flutter run
```
The app will **not** crash. Instead, it boots cleanly into a built-in **Configuration Guide Screen** (`ConfigErrorScreen`) showing you how to link your own Firebase project.

### 3. Connect Your Firebase Project
To unlock full registration, login, and attendance flows:
1. Enable **Email/Password** sign-in in your [Firebase Console](https://console.firebase.google.com/) and register an Android app with package name `com.example.attendance_app`.
2. Authenticate and configure via terminal:
   ```bash
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
   ```
3. Restart the app (`flutter run`). `lib/firebase_options.dart` is automatically generated and the app transitions straight into the authentication flow.

---

## 🧪 Running Tests & Static Analysis

Code quality is verified through strict linting and automated unit/widget tests:

```bash
# Check for lint issues or type errors
flutter analyze

# Execute unit and widget test suites
flutter test

# Build debug Android APK
flutter build apk --debug
```

---

## 🧭 Current Scope & Future Roadmap

Because the initial release was scoped as a clean foundational module, certain boundaries are intentional right now—and already architected for future expansion:

- **Current Scope (v1.0 — Offline-First Foundation):**
  - Attendance records are persisted locally via `SharedPreferences` + in-memory streams, isolated strictly by Firebase `uid`.
  - Verification photos are compressed and stored locally inside the app's `attendance_photos` directory *(clearing app data or uninstalling removes local photos)*.
  - Intentionally excludes GPS geofencing, facial recognition, shift management, leave approvals, and admin dashboards to keep the core UX focused and lightweight.

- **Ready for Custom Client & Backend Integration (v2.0 Roadmap):**
  - **REST API / Laravel (Herd) Backend Sync:** Swap `AttendanceService` & `StorageServices` to connect with a custom Laravel backend for centralized HR dashboards, role-based access, and payroll exports.
  - **Cloud Firestore & Storage Sync:** Activate real-time multi-device cloud synchronization using the pre-wired `FirestoreService` adapter.
  - **GPS & Geofence Validation:** Attach coordinates to the existing `location` field on `AttendanceRecord` for on-site verification.

---

## 🤝 Work With Me

I'm a Full-Stack & Mobile Developer passionate about building software that feels great to use and stays maintainable as businesses grow—from **Flutter** mobile apps to **Laravel** backends.

- **Looking to hire a developer for your engineering team?** Feel free to explore the commits, service contracts, and tests in this repo.
- **Need a custom attendance, HR, or mobile system tailored for your business?** This architecture is ready to be customized and connected to your company's backend.

📫 **Let's connect:** Reach out via my GitHub profile or email to discuss collaborations, freelance projects, or full-time opportunities!

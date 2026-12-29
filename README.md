# Cashora – ATM Safety Guide

**Cashora** is an offline-first Android mobile application built with **Flutter**, **Dart**, and **Material Design 3** to educate everyday banking users on ATM security, fraud prevention, customer rights, and rapid incident recovery.

---

## 1. Project Introduction

Automated Teller Machines (ATMs) remain a primary cash-access channel, yet many users encounter physical tampering, card skimming, PIN compromise, failed cash dispensations, and unclear dispute procedures. **Cashora – ATM Safety Guide** delivers structured, easy-to-follow safety checklists, fraud awareness guides, regulatory rights, troubleshooting steps, and interactive quizzes in a clean, distraction-free Android experience.

---

## 2. Problem Statement

- **Rising ATM Fraud:** Users often cannot recognize card skimmers, shimmers, cash-trapping devices, or shoulder-surfing tactics before inserting their cards.
- **Panic During Failures:** When an ATM retains a card or debits an account without dispensing cash, users frequently lack immediate, step-by-step guidance.
- **Low Awareness of Rights:** Many customers are unaware of bank liability rules, mandatory refund timelines, and official escalation channels.
- **Connectivity Gaps:** Security guidance is most needed at the ATM kiosk itself, where mobile data may be unreliable or unavailable.

---

## 3. Solution

Cashora provides a **100% offline-capable** Android companion designed around a calm **navy-blue, teal, and white** Material Design 3 interface with light and dark theme support:

- **Structured Knowledge Base:** Actionable checklists for pre-use inspection, PIN protection, fraud detection, and post-transaction habits.
- **Rapid Recovery Playbooks:** Step-by-step solutions for stuck cards, failed debits, and emergency card-blocking workflows.
- **Interactive Reinforcement:** Quizzes, daily tips, bookmarks, instant local search, and progress tracking backed by `SharedPreferences`.

---

## 4. Objectives

1. Deliver a responsive, accessible Material Design 3 Android application (`Cashora`) with light and dark themes.
2. Provide offline access to ATM safety, fraud awareness, customer rights, problem solutions, emergency guides, and reference material.
3. Reinforce user readiness through interactive quizzes, daily tips, bookmarks, search, and local progress tracking.
4. Maintain a clean, modular Flutter architecture verified continuously with `flutter analyze` and automated widget tests.

---

## 5. Technology Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **Framework** | Flutter `3.50.3` (stable) | Cross-platform UI toolkit targeting Android |
| **Language** | Dart `3.14.3` | Null-safe application logic |
| **UI System** | Material Design 3 (`material_ui: ^1.1.0`) | Navy-blue, teal, and white light/dark themes |
| **State Management** | `provider: ^6.1.2` | Reactive theme, auth & state propagation |
| **Local Storage** | `shared_preferences: ^2.5.6`, `flutter_secure_storage: ^9.2.4` | Offline persistence & encrypted session token storage |
| **Security & Hashing** | `crypto: ^3.0.6` | Salted SHA-256 password hashing (never plain-text) |
| **Testing & Linting** | `flutter_test`, `flutter_lints: ^6.0.0` | Static analysis and widget verification |

---

## 6. Initial Architecture

Cashora follows a layered, feature-oriented architecture:

- **Core Layer (`lib/core/`):** Application-wide constants (`AppStrings`, `AppIcons`), Material 3 themes, typography, and color tokens (`AppColors`, `AppTypography`, `AppTheme`, `ThemeProvider`), centralized named routing (`AppRoutes`, `AppRouter`), and local persistence (`LocalStorageService`).
- **Data Layer (`lib/data/`):** Typed domain models (`SafetyModule`) and repository classes (`ModuleRepository`) supplying structured content to the UI.
- **Features Layer (`lib/features/`):** Screen modules (`SplashScreen`, `DashboardScreen`, and upcoming feature modules).
- **Shared Layer (`lib/shared/`):** Reusable UI shell (`AppShell` with Material 3 `NavigationBar`) and design system components (`CashoraButton`, `CashoraCard`, `CashoraModuleCard`, `CashoraSectionHeader`, `CashoraBadge`, `ResponsiveContainer`, `ModulePlaceholderScreen`).

### Architecture Diagram

```mermaid
flowchart TD
    UI["Presentation Layer (SplashScreen, AppShell, DashboardScreen)"] --> State["State Layer (Provider / ThemeProvider)"]
    UI --> Router["Navigation Layer (AppRouter & AppRoutes)"]
    UI --> Repo["Repository Layer (ModuleRepository)"]
    State --> Storage["Local Storage (LocalStorageService / SharedPreferences)"]
    Repo --> Models["Data Models (SafetyModule)"]
```

---

## 6.1 UI Design System & Theme Structure

Cashora's Material Design 3 UI system is organized into three layers:

1. **Design Tokens & Theme (`lib/core/theme/` & `lib/core/constants/`):**
   - `AppColors`: Navy-blue (`#0A2540` / `#163A5F`), teal (`#008080` / `#00A896`), white/slate light surfaces, and deep-navy dark surfaces.
   - `AppTypography`: Complete `TextTheme` scale (`displaySmall` through `labelMedium`) tailored for light and dark contrast.
   - `AppTheme`: Configures `useMaterial3: true`, `ColorScheme.fromSeed`, `AppBarTheme`, `CardThemeData`, `NavigationBarThemeData`, `ElevatedButtonThemeData`, `OutlinedButtonThemeData`, `TextButtonThemeData`, and `InputDecorationTheme`.
   - `AppIcons`: Centralized domain icon registry (`AppIcons.safety`, `AppIcons.fraud`, `AppIcons.emergency`, etc.).
   - `ThemeProvider`: Persists `ThemeMode` via `LocalStorageService`.

2. **Reusable Components (`lib/shared/widgets/`):**
   - `CashoraButton`: Supports `primary`, `secondary`, `outline`, and `danger` variants, optional leading icon, and full-width mode.
   - `CashoraCard` & `CashoraModuleCard`: Standardized Material 3 card surfaces with tap ripple and module icon badges.
   - `CashoraSectionHeader`: Consistent section titles, subtitles, and trailing action links.
   - `CashoraBadge`: Pill-shaped status/category badges.

3. **Responsive Layout (`lib/shared/widgets/responsive_layout.dart`):**
   - `ResponsiveBreakpoints`: Adapts grid columns (`2` on compact phones `<600dp`, `3` on medium `600–899dp`, `4` on tablets `>=900dp`) and horizontal padding.
   - `ResponsiveContainer`: Constrains content to `960dp` max width on larger screens.

---

## 7. Planned Modules

| Module | Route | Status |
| :--- | :--- | :--- |
| **Splash & App Shell** | `/` , `/home` | Implemented (Animated Splash + Nav Shell) |
| **Dashboard** | `/home` | Implemented (Welcome, Search, Quick Actions, Daily Tip, Progress Summary, Categories, Drawer) |
| **Onboarding** | `/onboarding` | Implemented (3-slide PageView + local persistence) |
| **Authentication (Login / Register / Reset)** | `/login`, `/register`, `/forgot-password` | Implemented (Salted SHA-256, Secure Session, Password Strength, Email Verification) |
| **ATM Safety** | `/safety` | Implemented (6 Topics, Examples, Checklists, Bookmarks & Read Tracking) |
| **3-Step Learning Guide** | `/learning-guide` | Implemented (Before / During / After Stages, Illustrations, Previous/Next, Progress) |
| **Fraud Awareness** | `/fraud` | Implemented (7 Defensive Threats: Warning Signs, Prevention, Safe Response) |
| **Customer Rights** | `/rights` | Implemented (6 RBI-Referenced Topics, Source Dates & Copyable Links) |
| **ATM Problem Solutions** | `/solutions` | Implemented (6 Scenarios: Immediate Steps, Next Steps, Evidence, Escalation) |
| **Emergency Guide** | `/emergency` | Implemented (Indian Helplines 1930/112/14448, 5 Scenarios & Privacy Guarantee) |
| **Safety Quizzes** | `/quiz` | Implemented (108 Questions, Topic/Daily/Timed/Random/Final Modes, Search, Saved Qs & Certificate) |
| **Interactive Learning Lab** | `/interactive-learning` | Implemented (Simulations, Drag-and-Drop Fraud Match, Safe/Unsafe Sort & Step Order) |
| **Rewards & Achievements** | `/rewards` | Implemented (Levels, Points, Streaks, Daily/Weekly Challenges, Rewards & Goals) |
| **Case Studies & Deep Guides** | `/case-studies` | Implemented (8 RBI-Verified Case Studies, Inline Revision, Search & Bookmarks) |
| **Bookmarks** | `/bookmarks` | Implemented (Lessons, Safety Tips & Customer Rights, Filtering, Removal & Local Persistence) |
| **Search** | `/search` | Implemented (Global Offline Index, Suggestions, Results & Empty State) |
| **Daily Tips** | `/tips` | Implemented (Featured Daily Tip, Categorized & Previous Tips, Share & Bookmark) |
| **Progress Tracking** | `/progress` | Implemented (Module Breakdowns, Quiz Stats, Percentage & 6 Achievements) |
| **Reference Library** | `/library` | Implemented (ATM Safety, RBI Rights, Official Banking, Emergency Links & Contacts) |

---

## 8. Initial Folder Structure

```text
cashora_trial2/
├── android/
│   └── app/src/main/AndroidManifest.xml   # Android app label set to "Cashora"
├── lib/
│   ├── main.dart                          # App entry point & Provider setup
│   ├── app.dart                           # CashoraApp Material 3 root widget
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_icons.dart
│   │   │   └── app_strings.dart
│   │   ├── navigation/
│   │   │   ├── app_router.dart
│   │   │   └── app_routes.dart
│   │   ├── notifications/
│   │   │   └── notification_service.dart
│   │   ├── storage/
│   │   │   ├── local_storage_service.dart
│   │   │   └── storage_models.dart
│   │   └── theme/
│   │       ├── app_colors.dart
│   │       ├── app_theme.dart
│   │       ├── app_typography.dart
│   │       └── theme_provider.dart
│   ├── data/
│   │   ├── models/safety_module.dart
│   │   └── repositories/module_repository.dart
│   ├── features/
│   │   ├── atm_solutions/
│   │   │   ├── atm_problem_model.dart
│   │   │   ├── atm_solutions_repository.dart
│   │   │   └── atm_solutions_screen.dart
│   │   ├── auth/
│   │   │   ├── auth_gateway.dart
│   │   │   ├── auth_models.dart
│   │   │   ├── auth_provider.dart
│   │   │   ├── auth_validators.dart
│   │   │   ├── forgot_password_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   ├── bookmarks/
│   │   │   ├── bookmark_model.dart
│   │   │   ├── bookmark_provider.dart
│   │   │   ├── bookmark_repository.dart
│   │   │   └── bookmarks_screen.dart
│   │   ├── customer_rights/
│   │   │   ├── customer_right_model.dart
│   │   │   ├── customer_rights_repository.dart
│   │   │   └── customer_rights_screen.dart
│   │   ├── daily_tips/
│   │   │   ├── daily_tip_model.dart
│   │   │   ├── daily_tips_repository.dart
│   │   │   └── daily_tips_screen.dart
│   │   ├── education_hub/
│   │   │   ├── case_studies_screen.dart
│   │   │   ├── education_models.dart
│   │   │   └── education_repository.dart
│   │   ├── emergency/
│   │   │   ├── emergency_guide_model.dart
│   │   │   ├── emergency_repository.dart
│   │   │   └── emergency_screen.dart
│   │   ├── fraud_awareness/
│   │   │   ├── fraud_awareness_screen.dart
│   │   │   ├── fraud_repository.dart
│   │   │   └── fraud_topic_model.dart
│   │   ├── gamification/
│   │   │   ├── gamification_engine.dart
│   │   │   ├── gamification_models.dart
│   │   │   └── rewards_dashboard_screen.dart
│   │   ├── help_about/
│   │   │   └── help_about_screen.dart
│   │   ├── interactive_learning/
│   │   │   ├── interactive_learning_data.dart
│   │   │   └── interactive_learning_screen.dart
│   │   ├── learning_guide/
│   │   │   ├── learning_guide_repository.dart
│   │   │   ├── learning_guide_screen.dart
│   │   │   └── learning_stage_model.dart
│   │   ├── notifications/
│   │   │   └── notifications_screen.dart
│   │   ├── onboarding/
│   │   │   ├── onboarding_data.dart
│   │   │   └── onboarding_screen.dart
│   │   ├── progress/
│   │   │   ├── progress_calculator.dart
│   │   │   ├── progress_model.dart
│   │   │   └── progress_screen.dart
│   │   ├── profile/
│   │   │   ├── profile_screen.dart
│   │   │   └── settings_provider.dart
│   │   ├── quiz/
│   │   │   ├── quiz_models.dart
│   │   │   ├── quiz_question_bank.dart
│   │   │   ├── quiz_repository.dart
│   │   │   ├── quiz_results_view.dart
│   │   │   └── quiz_screen.dart
│   │   ├── reference_library/
│   │   │   ├── reference_model.dart
│   │   │   ├── reference_repository.dart
│   │   │   └── reference_library_screen.dart
│   │   ├── safety_basics/
│   │   │   ├── atm_safety_screen.dart
│   │   │   ├── safety_guide_model.dart
│   │   │   └── safety_guide_repository.dart
│   │   ├── search/
│   │   │   ├── search_model.dart
│   │   │   ├── search_repository.dart
│   │   │   └── search_screen.dart
│   │   ├── splash/
│   │   │   ├── splash_screen.dart
│   │   │   └── widgets/cashora_logo.dart
│   │   └── dashboard/dashboard_screen.dart
│   └── shared/
│       ├── utils/
│       │   └── share_helper.dart
│       └── widgets/
│           ├── app_shell.dart
│           ├── cashora_animated_reveal.dart
│           ├── cashora_badge.dart
│           ├── cashora_button.dart
│           ├── cashora_card.dart
│           ├── cashora_hero_header.dart
│           ├── cashora_section_header.dart
│           ├── module_placeholder_screen.dart
│           └── responsive_layout.dart
├── test/
│   ├── widget_test.dart                   # Core screens, onboarding, themes & accessibility tests
│   ├── app_navigation_test.dart           # All 22 routes, 5 bottom tabs, dark/tablet layout & quiz bank
│   ├── advanced_learning_test.dart        # 108-question bank, interactive lab, streaks & search
│   ├── gamification_test.dart             # Duplicate-safe lesson/quiz rewards, levels & challenges
│   ├── education_hub_test.dart            # RBI-verified case studies, search, revision & bookmarks
│   └── auth_test.dart                     # Registration, login, reset, verification, logout & session scope
├── pubspec.yaml
└── README.md
```

---

## 9. Proposed Technical Flow

1. **Startup:** `main.dart` initializes `WidgetsFlutterBinding` and `LocalStorageService` (`SharedPreferences`), then mounts `CashoraApp` with `ThemeProvider`.
2. **Android Native Launch & Splash Transition:** Android displays `@drawable/launch_background` (navy `#0A2540` with centered `ic_launcher_foreground`), then `SplashScreen` animates `CashoraLogo`, `AtmSafetyShieldIllustration`, `Cashora`, and `"Your Safety, Our Priority."` (`1100ms` fade/scale/slide) before checking `LocalStorageService.isOnboardingDone` after `1800ms`.
3. **Onboarding Flow (`/onboarding`):** First-time users are routed to `OnboardingScreen`, which presents 3 scrollable `PageView` slides (*ATM Safety First*, *Stop ATM Fraud*, *Know Your Customer Rights*), animated page indicators, `Skip`, `Next`, and `Get Started` controls. Completing or skipping saves `cashora_onboarding_done = true` in `SharedPreferences` and replaces the route with `AppRoutes.home`.
4. **Launcher Icon & Branding:** Adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml`) and density PNGs (`mipmap-mdpi` through `mipmap-xxxhdpi`) pair with `android:label="Cashora"`.
5. **Navigation Shell & Drawer Menu:** `AppShell` hosts the Material 3 `NavigationBar` (Home, Guides, Quiz, Library, Progress), top-bar actions (Search, Bookmarks, Light/Dark theme toggle), and a `Drawer` navigation menu linking directly to every Cashora module and theme switch.
6. **Home Dashboard (`DashboardScreen`):** Organizes the home experience into six functional sections:
   - **Welcome Banner:** Offline-ready badge, branding, and direct buttons for `Emergency Guide` (`/emergency`) and `Start Safety Check` (`/safety`).
   - **Search Bar:** Submits query text to `AppRoutes.search`.
   - **Quick Actions:** Four one-tap cards for Emergency, Take Quiz, Bookmarks, and Reference Library.
   - **Safety Tip of the Day:** Cycles through curated ATM tips inline with `Next Tip` and links to `/tips`.
   - **Progress Summary:** Reads `completedGuides`, `bookmarks`, and `quizzesCompleted` from `LocalStorageService` and links to `/progress`.
   - **Learning Categories:** Adaptive 2/3/4-column `GridView` of all 8 `SafetyModule` cards routed via `AppRouter.onGenerateRoute`.
7. **ATM Safety Basics Module (`/safety` & Guides Tab):**
   - **Data Layer:** `SafetyTopic` model and `SafetyGuideRepository` providing 6 topics (*Meaning of ATM Safety*, *Before Visiting an ATM*, *Checking Surroundings*, *Protecting PIN Privacy*, *Safe Card Handling*, and *Completing Transactions Safely*), each with a simple explanation, real-world example, and actionable checklist.
   - **UI & Persistence:** `AtmSafetyScreen` renders expandable topic cards, tracks read completion (`completedGuides`) and bookmarks (`bookmarks`) via `LocalStorageService`, and updates module read progress (`X / 6 Read`).
8. **Fraud Awareness Module (`/fraud`):**
   - **Data Layer:** `FraudTopic` model and `FraudRepository` covering 7 defensive threats (*Card Trapping*, *Card Skimming*, *Shoulder Surfing*, *Fake Assistance*, *Suspicious Devices*, *Phishing*, and *Social Engineering*) with risk levels, warning signs, prevention steps, and safe responses.
   - **UI & Persistence:** `FraudAwarenessScreen` renders expandable threat cards with risk badges, emergency escalation button (`/emergency`), bookmarking, and read-completion tracking (`X / 7 Read`).
9. **Customer Rights Module (`/rights`):**
   - **Data Layer:** `CustomerRightTopic` model and `CustomerRightsRepository` covering 6 verified Indian banking topics (*Failed ATM Transactions T+5 Rule*, *Unauthorized Transactions*, *Complaint Procedures*, *Transaction Receipts & Alerts*, *Customer Responsibilities*, and *RBI Integrated Ombudsman Redressal*), each tagged with an official `sourceTitle`, `sourceDate`, and `sourceUrl`.
   - **External Reference Handling:** To keep Cashora 100% offline-capable without third-party browser dependencies, `CustomerRightsScreen` displays verified RBI circular URLs inline and provides a `Copy Official Reference Link` action (`Clipboard.setData` + `SnackBar` confirmation), alongside bookmark and read-completion persistence.
10. **ATM Problem Solutions Module (`/solutions`):**
   - **Data Layer:** `AtmProblem` model and `AtmSolutionsRepository` covering 6 scenarios (*Cash Not Received*, *Incorrect Amount Dispensed*, *Card Retained*, *Failed/Timed-Out Transactions*, *Suspicious ATM Activity*, and *Unauthorized Transactions*).
   - **Solution Navigation Flow:** Each problem expands into structured **Immediate Steps**, **Next Steps**, and **Evidence to Keep**, with direct escalation buttons to `/emergency` and `/rights`, plus bookmark and read-completion tracking.
11. **Emergency Safety Guide (`/emergency`):**
   - **Data Layer:** `EmergencyScenario` and `OfficialHelpline` models in `EmergencyRepository` covering suspected fraud, lost/stolen cards, suspicious kiosk activity, unauthorized transactions, and contacting banks.
   - **Official Indian Reporting & Privacy:** Displays copyable official contacts (`1930`, `https://cybercrime.gov.in`, `112`, `14448 / https://cms.rbi.org.in`) alongside an explicit privacy guarantee that Cashora never collects ATM PINs, OTPs, CVVs, or card numbers.
12. **Illustrated 3-Step ATM Learning Guide (`/learning-guide`):**
   - **Workflow:** Guides users sequentially through *Before Using ATM*, *During ATM Use*, and *After Completing Transaction* with custom stage illustrations, numbered action steps, `Previous` / `Next` / `Finish Guide` navigation, step dots, `LinearProgressIndicator`, and completion status persisted to `LocalStorageService.completedGuides`.
13. **Interactive Quiz Engine (`/quiz` & Quiz Tab):**
   - **Models & Content:** `QuizDifficulty` (`beginner`, `intermediate`, `advanced`), `QuizQuestion`, `QuizAnswerRecord`, and `QuizResultSummary` in `quiz_models.dart`, with 12 four-option questions in `QuizRepository`.
   - **Question-Processing Flow:** Users select a difficulty level, pick one of four options, submit to validate correctness immediately with an inline explanation, advance through all questions, and persist `quizzesCompleted` + `bestQuizScore` in `LocalStorageService`.
   - **Results & Certificate Generation (`QuizResultsView`):** Computes score, percentage (`((score / total) * 100).round()`), correct/incorrect counts, expandable **Review Answers** with per-question explanations, **Retry Quiz**, and **Download Certificate**, which captures the styled `RepaintBoundary` certificate card via `toImage(pixelRatio: 2.0)` and writes a PNG file locally.
14. **Bookmarks Module (`/bookmarks`):**
   - **Architecture & Data Flow:** `BookmarkProvider` (`ChangeNotifier`) reads and writes saved IDs (`cashora_bookmarks`) via `LocalStorageService`. `BookmarkRepository` resolves saved IDs into unified `BookmarkItem` entries across ATM Safety, Fraud Awareness, ATM Solutions (`Lessons`), `Safety Tips` (including Dashboard daily tips), and `Customer Rights`.
   - **UI (`BookmarksScreen`):** Supports category `FilterChip` filtering (`All`, `Lessons`, `Safety Tips`, `Customer Rights`), tapping any saved card to jump to its source module, and removing bookmarks with instant persistence.
15. **Global Search Engine (`/search`):**
   - **Index & Processing Flow:** `SearchRepository` aggregates all `SafetyTopic`, `FraudTopic`, `CustomerRightTopic`, `AtmProblem`, and `dailySafetyTips` entries into a unified offline `SearchEntry` index.
   - **UI (`SearchScreen`):** Supports pre-filled queries from the Dashboard search bar, quick `ActionChip` suggestions (*PIN*, *Skimming*, *Card Retained*, *T+5*, *1930*, *Phishing*, *Receipt*, *Cash Not Received*), category-badged results with route navigation, and helpful no-results guidance.
16. **Daily Safety Tips Module (`/tips`):**
   - **Content & Categories:** `DailyTip` model and `DailyTipsRepository` organize 7 tips across `PIN Privacy`, `Card Security`, `Fraud Prevention`, and `Post-Transaction` with day labels (`Today`, `Yesterday`, etc.).
   - **Display & Share Flow:** `DailyTipsScreen` highlights Today's Tip in a gradient card, renders previous tips with category `FilterChip` filtering, supports reactive bookmarking via `BookmarkProvider`, and provides `Share Tip` (copies formatted text to clipboard with `SnackBar` confirmation).
17. **Learning Progress Module (`/progress` & Progress Tab):**
   - **Calculation & Tracking (`ProgressCalculator`):** Computes `completedLessons` vs. `totalLessons` across ATM Safety (6), 3-Step Learning Guide (3), Fraud Awareness (7), Customer Rights (6), and ATM Problem Solutions (6), deriving `overallPercentage`, `bestQuizScore`, `quizzesCompleted`, `bookmarksCount`, and 6 unlockable `AchievementBadge` milestones.
   - **Dashboard (`ProgressScreen`):** Displays an overview progress banner, 4-card statistics grid, interactive per-module progress bars, and achievement cards.
18. **Local Database & Persistence Flow (`lib/core/storage/`):**
   - **Data Models (`storage_models.dart`):** Typed JSON-serializable models `StoredQuizResult`, `UserSettings`, and `LearningProgressSnapshot`.
   - **Storage Service (`LocalStorageService`):** Persists onboarding (`cashora_onboarding_done`), bookmarks (`cashora_bookmarks`), completed lessons (`cashora_completed_guides`), quiz history & best score (`cashora_quiz_history`, `cashora_quizzes_completed`, `cashora_best_quiz_score`), user settings (`cashora_user_settings`, `cashora_theme_mode`), and a synchronized `LearningProgressSnapshot` (`cashora_progress_snapshot`) using `SharedPreferences`.
19. **Profile & Settings Module (`/profile`):**
   - **Settings State (`SettingsProvider`):** Persists `textScale` (`0.9x` Small, `1.0x` Standard, `1.15x` Large, `1.3x` XL), `remindersEnabled`, `dailyTipsEnabled`, and reminder time in `UserSettings`. `CashoraApp` applies `MediaQuery.textScaler` globally.
   - **UI (`ProfileScreen`):** Displays learner stats, unlocked achievements, `SegmentedButton` theme switcher (System/Light/Dark), text-size selector, notification switches, and `Reset Learning Progress` with confirmation `AlertDialog`.
20. **Notification System (`/notifications`):**
   - **Android Compatibility:** Declares `android.permission.POST_NOTIFICATIONS` in `AndroidManifest.xml` and implements a native `NotificationChannel` (`cashora_safety_reminders`), `NotificationCompat` local alerts, and Android 13+ runtime permission handling in `MainActivity.kt` via `MethodChannel('com.cashora.cashora/notifications')`.
   - **Lifecycle & Configuration (`NotificationService` & `NotificationsScreen`):** Allows enabling/disabling learning reminders and daily tips, requesting OS permission, picking a preferred reminder time, cancelling reminders, and triggering a sample safety notification.
21. **Reference Library Module (`/library` & Library Tab):**
   - **Data & Categories:** `ReferenceEntry` and `ReferenceRepository` organize 10 offline resources across `ATM Safety`, `Customer Rights`, `Official Banking`, `Emergency Links`, and `Useful Contacts` (`1930`, `14448`, `112`, `https://cms.rbi.org.in`, `https://www.npci.org.in`, `https://cybercrime.gov.in`).
   - **External-Resource Flow:** `ReferenceLibraryScreen` supports category `FilterChip` filtering, one-tap copy for official URLs/helplines (`Clipboard.setData`), and direct `Open Guide` navigation into linked Cashora modules.
22. **Share, Help, FAQ & About Module (`/help-about`):**
   - **Sharing Flow (`ShareHelper`):** Formats and copies safety tips, learning progress summaries, and quiz achievements (also integrated into `QuizResultsView`) to the device clipboard with `SnackBar` confirmation.
   - **Help, FAQ & About (`HelpAboutScreen`):** Provides Cashora app overview, step-by-step usage help, expandable FAQ `ExpansionTile` cards, and copyable support/helpline contacts (`1930`, `cybercrime.gov.in`).
23. **Accessibility & Performance:**
   - **Color Contrast & Tap Targets:** Strengthened secondary text contrast in `AppTypography` (`#334155` light, `#E2E8F0` dark) and enabled `MaterialTapTargetSize.padded` across both `AppTheme` modes.
   - **Screen Readers & Font Scaling:** Added `Semantics` headers/labels to `CashoraSectionHeader`, `CashoraModuleCard`, and `SplashScreen`; combined OS `textScaler` with `SettingsProvider.textScale` clamped safely between `0.85x` and `1.5x`.
   - **Reduced Motion & Responsive Rendering:** Added `CashoraAnimatedReveal` respecting `MediaQuery.disableAnimationsOf(context)` alongside adaptive `ResponsiveBreakpoints` (2/3/4 columns).
24. **Professional UI/UX Enhancement:**
   - **Hero Banners (`CashoraHeroHeader`):** Standardized navy-to-teal gradient headers with subtle decorative geometry across Dashboard, Progress, and Profile screens.
   - **Smooth Transitions & Cards:** Added `AnimatedSwitcher` tab transitions and branded `AppBar` shield emblem in `AppShell`, `FadeUpwardsPageTransitionsBuilder` in `AppTheme`, and refined `18px` elevated cards with directional chevron indicators in `CashoraModuleCard`.
25. **Advanced Interactive Learning & User Engagement (`/quiz` & `/interactive-learning`):**
   - **108-Question Bank (`quiz_question_bank.dart` & `QuizRepository`):** Expands the quiz system to 108 questions across 6 topics (`ATM Card Safety`, `PIN Protection`, `Skimming & Fraud`, `Cash & Failed Txns`, `Customer Rights`, `Digital & Emergency`) and 3 question types (`Multiple Choice`, `True / False`, `Scenario`).
   - **Quiz Modes & Analytics (`QuizScreen` & `QuizResultsView`):** Supports Beginner/Intermediate/Advanced levels, topic-wise quizzes, Daily Quiz (date-seeded), Timed Quiz (countdown timer), Randomized Revision, Final Assessment (15 questions), searchable question bank, saved questions, recent quiz history, weak-topic recommendations, and **Retry Incorrect**.
   - **Interactive Learning Lab (`InteractiveLearningScreen`):** Four interactive tabs—*ATM Decision-Making Scenarios*, *Match Fraud to Warning Sign* (drag-and-drop + tap), *Safe vs. Unsafe Practices*, and *Order the ATM Safety Sequence*—awarding points and streaks in `LocalStorageService`.
   - **User Engagement (`ProgressScreen` & `LocalStorageService`):** Tracks `totalPoints`, `streakDays`, `dailyGoalLessons`, `completedChallenges`, and per-topic accuracy (`topicAccuracy`) with progress levels and motivational guidance.
26. **Gamification & Rewards Dashboard (`/rewards`):**
   - **Duplicate-Safe Rewards (`LocalStorageService`):** Tracks `rewardedLessons`, `rewardedQuizzes`, `completedChallenges`, and `unlockedRewards` so completing lessons (`+25 pts`), quizzes, challenges, and rewards cannot award duplicate points.
   - **Levels, Challenges & Goals (`GamificationEngine` & `RewardsDashboardScreen`):** Computes 5 user tiers (*Safety Novice* to *ATM Guardian*), daily and weekly challenges with claimable bonus points, configurable daily lesson and weekly quiz goals, unlockable emblems/titles, and achievement badges.
27. **Case Studies & Topic-Based Education (`/case-studies`):**
   - **Verified Content (`EducationRepository`):** 8 beginner-friendly real-world case studies covering Card & PIN Protection, Skimming Awareness, Failed Transactions (T+5 Rule), Retained Cards, Unauthorized Withdrawals (`1930` / Zero Liability), ATM Accessibility (Talking ATMs & tactile key 5), Complaint Procedures (RB-IOS 2021), and Digital Fraud Awareness, each with verified RBI circular dates and copyable reference URLs.
   - **Interactive Revision & Persistence (`CaseStudiesScreen`):** Includes keyword search, topic `FilterChip` filtering, inline revision questions with instant explanations, and local bookmark + duplicate-safe read-point persistence (also indexed in `SearchRepository` and `BookmarkRepository`).
28. **Authentication, Session Management & Scoped Progress (`/login`, `/register`, `/forgot-password`):**
   - **Architecture (`lib/features/auth/`):** `AuthGateway` abstracts authentication behind `LocalSecureAuthGateway` (salted SHA-256 password hashing via `crypto` and encrypted session tokens via `flutter_secure_storage`), managed reactively by `AuthProvider`. No plain-text passwords, PINs, OTPs, or card numbers are ever stored.
   - **Registration & Validation (`RegisterScreen` & `AuthValidators`):** Validates full name, email, 8+ character password (blocking 4–6 digit PINs), live 4-tier password strength meter (*Weak* to *Strong*), confirm password, and Terms & Conditions acceptance.
   - **Login, Password Reset & Session (`LoginScreen` & `ForgotPasswordScreen`):** Supports show/hide password, *Remember me* (`30-day` vs `1-day` session expiry), email/password reset, optional Google Sign-In placeholder (requiring Firebase `google-services.json` if enabled), and automatic session restoration on app startup.
   - **Account-Scoped Progress & Profile (`ProfileScreen` & `LocalStorageService`):** `LocalStorageService.setActiveUserScope(uid)` associates bookmarks, completed lessons, quiz scores, streaks, points, challenges, and rewards with the signed-in user; `ProfileScreen` adds display name editing, email verification status/action, and logout.

### Application Flow Diagram

```mermaid
flowchart LR
    Start(["App Launch"]) --> Native["Android LaunchTheme (#0A2540 + Logo)"]
    Native --> Init["Init LocalStorageService & ThemeProvider"]
    Init --> Splash["SplashScreen (1800ms Animation)"]
    Splash -->|"isOnboardingDone == false"| Onboarding["OnboardingScreen (3 Slides: Safety, Fraud, Rights)"]
    Onboarding -->|"Skip / Get Started -> Save Flag"| Shell["AppShell (NavigationBar + Drawer)"]
    Splash -->|"isOnboardingDone == true"| Shell
    Shell --> Home["DashboardScreen"]
    Home --> Search["Search Bar -> /search"]
    Home --> Quick["Quick Actions -> /emergency, /quiz, /bookmarks, /library"]
    Home --> Tip["Safety Tip of the Day -> /tips"]
    Home --> Prog["Progress Summary -> /progress"]
    Home --> Categories["Learning Categories -> Module Routes"]
    Shell --> Tabs["Bottom Tabs: Home / Guides / Quiz / Library / Progress"]
```

---

## 10. Installation, Testing & Release APK Delivery

### Prerequisites & Setup
```bash
git clone https://github.com/MeghaVarshini0203/sample_1.git
cd sample_1
flutter pub get
```

### Static Analysis & Automated Tests
- **Static Analysis:** `flutter analyze` — `No issues found!`
- **Widget & Integration Tests:** `flutter test` — `All tests passed!` (41/41 tests across `test/widget_test.dart`, `test/app_navigation_test.dart`, `test/advanced_learning_test.dart`, `test/gamification_test.dart`, `test/education_hub_test.dart`, and `test/auth_test.dart` covering all 22 routes, authentication, session persistence, scoped progress, 108-question bank, interactive activities, RBI-verified case studies, duplicate-safe gamification rewards, dark mode tablet layout, and all core modules)

### Android Release Configuration & APK Build
- **Application ID:** `com.cashora.cashora`
- **App Name:** `Cashora` (`android/app/src/main/AndroidManifest.xml`)
- **Version:** `1.0.0+1`
- **Permissions:** `android.permission.POST_NOTIFICATIONS` (for optional local safety reminders)
- **Build Command:**
  ```bash
  flutter clean
  flutter pub get
  flutter analyze
  flutter test
  flutter build apk --release
  ```
- **Verified Release APK:** `build/app/outputs/flutter-apk/app-release.apk` (~`50.4 MB`)
- **Install on Android Device:**
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-release.apk
  ```
  Or transfer `app-release.apk` to an Android device and open it to install.

### Signed Play Store / Production Release Setup
The repository keeps signing credentials excluded via `.gitignore` (`android/key.properties`, `**/*.jks`, `**/*.keystore`). To sign with your own upload key:
1. Generate a keystore (kept outside the repo):
   `keytool -genkey -v -keystore cashora-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias cashora`
2. Create `android/key.properties` locally with `storePassword`, `keyPassword`, `keyAlias`, and `storeFile` (never commit this file).
3. Configure `signingConfigs.release` in `android/app/build.gradle.kts` to read `key.properties` and run `flutter build apk --release` or `flutter build appbundle --release`.

---

## 11. GitHub, Future Scope & Developer Details

- **GitHub Repository:** https://github.com/MeghaVarshini0203/sample_1.git (branch `master`)
- **Future Scope:** Multi-language localization (Hindi, Tamil, Telugu, etc.), scheduled background WorkManager notifications, and interactive bank-specific helpline directory.
- **Developer:** MeghaVarshini (`MeghaVarshini0203`)

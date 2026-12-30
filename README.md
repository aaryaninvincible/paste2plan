# ⚡ Paste2Plan — AI-Powered Daily Execution & Schedule Automation

> **"Paste any text schedule and instantly convert it into a fully automated daily routine with alarms, reminders, notifications, widgets, and progress tracking."**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material_3-Modern_Glassmorphism-7C3AED?style=for-the-badge)
![Android](https://img.shields.io/badge/Android-Widgets_%26_Exact_Alarms-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![State](https://img.shields.io/badge/State-Riverpod_2.5-4527A0?style=for-the-badge)

---

## Where to start

Paste a short schedule with two times and inspect the parsed entries. Test reminders on a physical Android device after reviewing notification and alarm permissions.

## 🚀 Core Value Proposition
Paste2Plan bridges the gap between AI text output and real-world execution. Whenever you ask ChatGPT, Gemini, or Claude for a study schedule, workout routine, or deep work plan, Paste2Plan turns that plain text into:
- ⏰ **Batch Exact Alarms** with customized tones (Focus chime, Gym horn, Sunrise melody).
- 🔔 **Rich Material 3 Notifications** with interactive action buttons (`Mark Complete`, `Snooze 10m`, `Reschedule`).
- 📱 **Android Home Screen Widgets** (Next Task, Timeline, Daily Progress).
- 🔄 **Smart Conflict-Free Rescheduling** when an event is missed or delayed.
- 🎮 **Gamified XP & Level Progression** with streak tracking and achievement badges.
- 🎯 **Integrated Pomodoro Focus Mode** with automated DND triggers.
- 🌐 **100% Offline Support** with an intelligent heuristic regex parser + optional Gemini 1.5 Flash API extraction.

---

## 🏛️ App Architecture (Clean Architecture + MVVM)

```
lib/
├── main.dart                      # App entry point, Service initialization & ProviderScope
├── core/
│   ├── constants/
│   │   ├── app_colors.dart        # Cyber violet, neon cyan & glassmorphic palette
│   │   ├── app_typography.dart    # Outfit & Inter typography system
│   │   └── sound_constants.dart   # Audio mapping for study, gym, sleep, meetings
│   ├── theme/
│   │   └── app_theme.dart         # Material 3 Dark & Light themes with glassmorphism
│   ├── utils/
│   │   ├── schedule_parser.dart   # Offline natural language parser (regex & heuristics)
│   │   ├── date_time_utils.dart   # Time formatting, range calculation, duration helpers
│   │   └── reschedule_engine.dart # Conflict-free dynamic rescheduling algorithm
│   ├── services/
│   │   ├── alarm_service.dart     # Android Alarm Manager & exact wake-lock alarms
│   │   ├── notification_service.dart # Awesome Notifications (full-screen alerts & actions)
│   │   ├── widget_service.dart    # Android Home Widget provider synchronization
│   │   ├── gemini_ai_service.dart # Gemini 1.5 Flash API routine & parsing integration
│   │   ├── speech_service.dart    # Voice dictation routine input
│   │   ├── calendar_sync_service.dart # Device calendar & Google Calendar sync
│   │   ├── pdf_export_service.dart# PDF schedule generation, printing, text sharing
│   │   └── local_storage_service.dart # Hive / SharedPreferences persistent caching
│   └── widgets/
│       ├── glass_card.dart        # BackdropFilter blur container with glass borders
│       ├── glowing_button.dart    # Neon gradient button with loading indicators
│       ├── modern_progress_ring.dart # Animated circular progress ring
│       ├── streak_badge.dart      # Gamification streak flame badge
│       ├── timeline_card.dart     # Actionable daily timeline item card
│       └── animated_category_pill.dart # Category tags (Study, Gym, Work, Sleep)
├── models/
│   ├── task_item.dart             # Scheduled task model (times, sounds, XP, alarms)
│   ├── daily_plan.dart            # Daily plan container with progress calculations
│   ├── habit_item.dart            # Habit streak model with completion history
│   ├── user_stats.dart            # XP, Level, Ranks, and Achievement badges
│   └── focus_session.dart         # Pomodoro focus session log
├── providers/
│   ├── plan_state_provider.dart   # Schedule extraction, batch alarm generation
│   ├── habit_provider.dart        # Daily habit streaks & check-ins
│   ├── gamification_provider.dart # XP calculation, rank titles, level up triggers
│   ├── focus_timer_provider.dart  # Pomodoro countdown, DND toggle
│   ├── theme_provider.dart        # Dark / Light theme mode
│   └── ai_prompts_provider.dart   # AI prompt presets & generator
└── screens/
    ├── splash_screen.dart          # Animated particle & logo splash screen
    ├── onboarding_screen.dart      # 3-step visual feature walkthrough
    ├── main_navigation_wrapper.dart# Bottom navigation bar with fluid transitions
    ├── home_dashboard_screen.dart  # Daily progress, next alarm banner, timeline cards
    ├── schedule_editor_screen.dart # Core USP: Paste, Voice, Smart Parse, Generate Plan
    ├── ai_planner_screen.dart      # AI routine architect with curated prompt presets
    ├── calendar_view_screen.dart   # Week view & Google Calendar sync
    ├── habit_tracker_screen.dart   # Habit streaks & consistency score
    ├── analytics_screen.dart       # Velocity charts & category time distribution
    ├── widget_settings_screen.dart # Android home screen widget preview & sync
    ├── profile_screen.dart         # XP level bar, badges, theme, API key settings
    └── focus_mode_screen.dart      # Fullscreen Pomodoro timer with DND
```

---

## 📱 Database Schema (JSON / Hive Local Storage)

### `TaskItem`
```json
{
  "id": "uuid-v4-string",
  "title": "Study AI & Machine Learning",
  "startHour": 9,
  "startMinute": 0,
  "endHour": 11,
  "endMinute": 30,
  "durationMinutes": 150,
  "category": "study",
  "priority": "high",
  "soundTone": "resource://raw/res_sound_study",
  "isAlarmEnabled": true,
  "isNotificationEnabled": true,
  "isCompleted": false,
  "isRecurring": false,
  "recurrenceDays": [1, 2, 3, 4, 5],
  "xpReward": 75,
  "notes": "Chapter 4 transformers",
  "scheduledDate": "2026-09-04T09:00:00.000Z"
}
```

### `DailyPlan`
```json
{
  "id": "uuid-v4-string",
  "title": "Today's Execution Plan",
  "rawInputText": "6:00 AM Wake Up\n9:00 AM Study AI...",
  "tasks": [ /* TaskItem objects */ ],
  "createdAt": "2026-09-04T08:00:00.000Z",
  "planDate": "2026-09-04T00:00:00.000Z",
  "isArchived": false
}
```

### `HabitItem`
```json
{
  "id": "uuid-v4-string",
  "title": "Morning 30m Workout",
  "description": "Cardio and mobility",
  "category": "gym",
  "targetDaysPerWeek": 7,
  "currentStreak": 7,
  "bestStreak": 14,
  "completedDates": ["2026-09-01", "2026-09-02", "2026-09-03", "2026-09-04"],
  "xpReward": 75,
  "reminderTime": "06:00 AM"
}
```

---

## 🔔 Native Android Permissions & Manifest Configurations

In `android/app/src/main/AndroidManifest.xml`:
- `android.permission.SCHEDULE_EXACT_ALARM`: Exact scheduled alarms
- `android.permission.USE_EXACT_ALARM`: Exact alarm triggers on Android 13+
- `android.permission.WAKE_LOCK`: Turns screen on when alarm fires
- `android.permission.RECEIVE_BOOT_COMPLETED`: Restores alarms after phone reboot
- `android.permission.POST_NOTIFICATIONS`: Android 13+ runtime notification permissions
- `android.permission.USE_FULL_SCREEN_INTENT`: Full-screen lock screen alarm UI
- `android.permission.RECORD_AUDIO`: Voice routine dictation
- `android.permission.READ_CALENDAR` & `WRITE_CALENDAR`: Google / Device calendar synchronization

---

## 🛠️ How to Build and Run

### Prerequisites
1. Flutter SDK `>= 3.2.0`
2. Android SDK with API 34+
3. Java JDK 17

### Installation
```bash
# Clone the repository
git clone https://github.com/aryan/paste2plan.git
cd paste2plan

# Install dependencies
flutter pub get

# Run on connected Android device / emulator
flutter run
```

---

## 🌟 Key Highlights & Differentiators

| Feature | Paste2Plan | Standard Alarm Apps | Traditional Task Apps |
| :--- | :---: | :---: | :---: |
| **Instant Text-to-Alarm Parsing** | ✅ **1-Click** | ❌ Manual 1-by-1 | ❌ No alarms created |
| **Smart Conflict-Free Rescheduling** | ✅ **Auto-Adjusts** | ❌ None | ❌ Manual |
| **Activity-Specific Sounds (Gym, Study, Sleep)** | ✅ **Automated** | ❌ Generic tones | ❌ None |
| **Interactive Android Home Widgets** | ✅ **Live Synced** | ❌ Limited | ⚠️ Static |
| **Full Offline Regex Engine** | ✅ **Works Anywhere** | ✅ | ⚠️ Often needs Cloud |
| **Gamified XP, Ranks & Badges** | ✅ **Built-in** | ❌ None | ⚠️ Basic |
| **Pomodoro Focus Mode with DND** | ✅ **Integrated** | ❌ None | ❌ Separate app |

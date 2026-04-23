# True Voice (ARTICULATE)

AI-powered speech and vocabulary coaching app built with Flutter.

True Voice helps learners improve pronunciation, meaning accuracy, and natural usage through a daily challenge flow, adaptive word difficulty, AI feedback, streak tracking, and reminder notifications.

## Highlights

- Splash-first onboarding experience
- Two learning modes:
	- General Learning
	- Target a Weakness
- Three adaptive levels for General mode:
	- Beginner
	- Intermediate
	- Expert
- 3-step daily task flow:
	- Pronounce/Speak
	- Meaning/Write
	- Use/Aware
- AI-generated 7-day challenge plans
- AI feedback with skill breakdown:
	- Pronunciation score (1-10)
	- Meaning Accuracy score (1-10)
	- Natural Usage score (1-10)
- Streak tracking and progress calendar
- Daily + weekly local notifications
- Social links integration (WhatsApp, LinkedIn, GitHub, and more)

## Tech Stack

- Flutter (Dart SDK ^3.10.7)
- State management: flutter_riverpod
- Local persistence: hive + hive_flutter
- Networking: http
- Notifications: flutter_local_notifications + timezone + flutter_timezone
- Speech playback: flutter_tts
- External links: url_launcher
- Icons: font_awesome_flutter

## Architecture Overview

- Entry and routes: `lib/main.dart`
- App state + business logic: `lib/state/task_progress_provider.dart`
- AI integration service: `lib/services/ai_service.dart`
- Persistence repository: `lib/services/app_repository.dart`
- Notification scheduler: `lib/services/notification_scheduler_service.dart`
- Screens: `lib/screens/*`
- Reusable widgets: `lib/widgets/*`

### Data Models

- User profile and preferences: `UserModel`
- Learning plan: `PlanModel`, `DailyPlan`
- Daily progress and mission items: `TaskProgressModel`
- Feedback response and scored dimensions: `FeedbackModel`, `FeedbackResponse`

## App Flow

1. **Splash** checks whether a plan already exists.
2. If no plan: **Onboarding** selects mode/level and generates plan.
3. User lands on **Home** for today’s word and missions.
4. User completes **Task** (3-step challenge).
5. App generates AI **Feedback** and updates streak/progress.
6. **Progress** and **Profile** provide long-term tracking + settings.

## Environment Configuration

The app supports OpenRouter-compatible AI endpoints via compile-time defines.

### Required for live AI

- `OPENROUTER_API_KEY`

### Optional

- `AI_BASE_URL` (defaults to OpenRouter chat completions endpoint)
- `AI_MODELS` (comma-separated model IDs)
- `OPENROUTER_SITE_URL`
- `OPENROUTER_APP_NAME`

If API settings are unavailable or fail, the app falls back to deterministic mock output.

## Getting Started

### 1) Install dependencies

```bash
flutter pub get
```

### 2) Run app (with AI key)

```bash
flutter run --dart-define=OPENROUTER_API_KEY=YOUR_KEY_HERE
```

### 3) Static analysis

```bash
flutter analyze
```

### 4) Run tests

```bash
flutter test
```

## Build

### Android release APK

```bash
flutter build apk --release --dart-define=OPENROUTER_API_KEY=YOUR_KEY_HERE
```

Output:

- `build/app/outputs/flutter-apk/app-release.apk`

## Notifications

- Initializes on app start and requests permissions on Android.
- Schedules up to 3 daily reminder notifications.
- Schedules a recurring weekly recap notification.
- Daily reminders can be toggled in Profile settings.

## Social Links Included

The app includes quick links to:

- Facebook
- WhatsApp
- Instagram
- X (Twitter)
- TikTok
- LinkedIn
- GitHub

## Current Android Config Notes

- Core library desugaring is enabled (`desugar_jdk_libs:2.1.5`)
- Release build currently uses debug signing config in `android/app/build.gradle.kts`

Before publishing to Play Store, configure production signing and app IDs.

## Recommended Production Hardening

- Rotate API keys if previously exposed in terminal history
- Use CI/CD secrets for `--dart-define` values
- Replace debug signing with release keystore
- Set stable applicationId and package name
- Add privacy policy and support contact links

## Project Structure (Top Level)

```text
lib/
	models/
	navigation/
	screens/
	services/
	state/
	theme/
	widgets/
test/
android/
ios/
```

## Troubleshooting

- **AI plan/feedback not loading**: verify internet and `OPENROUTER_API_KEY`.
- **Notifications not showing**: confirm Android notification permission is granted.
- **Unexpected startup behavior**: clear app data and relaunch to reset local Hive state.

## License

Private project (`publish_to: none`). Add a license file if you plan to open-source.

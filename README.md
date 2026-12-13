![Bloom](docs/bloom.svg)

Bloom is a Flutter app for tracking periods, symptoms, and moods. Log a day in a few taps, review your cycle history on the calendar, or export a PDF for your next appointment.

## Features

- **Daily check-ins** — Record flow, cramps, mood, and symptoms. Search past notes by keyword.
- **Cycle history** — Add past periods and see intervals between recorded start dates. The latest cycle stays pending until the next period starts.
- **PDF reports** — Export your period history, averages, and up to 20 recent daily entries.

## Privacy

Bloom saves records locally. Approving partner sync sends an encrypted copy of your records, including notes and chat history, through the [relay](server/README.md). When configured, Bloom AI can send messages and recent health data to the AI provider.

Cycle predictions are estimates. Bloom is for tracking, not diagnosis or contraception.

## Run locally

Use [Flutter](https://docs.flutter.dev/get-started/install) with Dart 3.10.8 or later.

```sh
flutter pub get
flutter run
```

For optional AI features, set `BLOOM_AI_KEY` in your shell and run `flutter run --dart-define=BLOOM_AI_KEY="$BLOOM_AI_KEY"`. Keep personal keys out of distributed builds.

## Test and build

```sh
flutter test
flutter build apk --release --split-per-abi --target-platform android-arm64
```

The ARM64 APK is written to `build/app/outputs/flutter-apk/`. The current Android configuration uses debug signing for local testing.

# Maaser Tracker

A Flutter app for recording income, maaser contributions, and eligible
deductions. It provides annual and monthly summaries in both Gregorian and
Hebrew calendar order and syncs each authenticated user's data through
Firebase Firestore.

## Supported platforms

Firebase is currently configured for Android and iOS. The generated desktop
and web runner folders are present, but those platforms require their own
Firebase configuration before they can run.

## Requirements

- Flutter with Dart 3.3 or newer
- Access to the configured Firebase project
- An Android or iOS development environment

## Setup

```sh
flutter pub get
flutter run
```

Users sign in with email and password and must verify their email before using
the tracker. Transactions are stored at `users/{uid}/cashFlows` in Firestore.

## Quality checks

```sh
flutter analyze
flutter test
```

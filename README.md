# Maaser Tracker

A Flutter mobile app for tracking *maaser* (charitable giving). It brings income,
deductions, donations, and progress towards a giving goal into one place, with
a choice of Gregorian or Hebrew calendar years.

## Features

- Record, edit, and delete income, maaser contributions, and deductions.
- View annual totals, monthly breakdowns, and recent transactions.
- See progress towards a 10% giving target based on income less recorded
  deductions. For example, $1,000 in income, $100 in deductions, and $75 in
  contributions leaves $15 towards a $90 target.
- Switch between Gregorian and Hebrew calendars, including the additional Adar
  in a Hebrew leap year.
- Sign in with email and password, verify the email, and sync transactions
  with Firebase Cloud Firestore.

This is a tracking tool, not a determination of which deductions or
contributions qualify under Jewish law.

## Architecture

| Component | Responsibility |
| --- | --- |
| Flutter / Dart | Cross-platform UI and transaction models |
| Provider (`ChangeNotifier`) | Transaction state, filtering, and live updates |
| Firebase Authentication | Email/password sign-in and an email-verification screen |
| Cloud Firestore | Transaction persistence and live snapshot subscriptions |
| `kosher_dart` and `intl` | Hebrew date conversion and date/number formatting |

`lib/main.dart` initializes Firebase and the state provider.
`lib/providers/cash_flow_provider.dart` manages the authenticated user's
transaction stream, while `lib/expenses.dart` renders the dashboard.
The transaction model lives under `lib/models/`, and the calendar
implementation under `lib/utils/hebrew_calendar.dart`.

## Run locally

Requirements:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.3 or
  newer (Dart 3.x).
- Android emulator/device, or a macOS/Xcode environment for iOS.
- A separate Firebase development project.

The current Firebase initialization supports Android and iOS; the generated
desktop and web runners are present but are not configured in the app.

1. Clone the repository and install the project dependencies:

   ```sh
   git clone https://github.com/FinityS/MaaserTracker.git
   cd MaaserTracker
   flutter pub get
   ```

2. Create your own Firebase project, enable **Email/Password** authentication,
   and create a Cloud Firestore database. Follow the
   [FlutterFire setup guide](https://firebase.google.com/docs/flutter/setup)
   to install the Firebase CLI and FlutterFire CLI and connect the app to
   that development project.

   ```sh
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   Select your development project and Android and/or iOS. Regenerate the
   Firebase configuration rather than using the existing project's settings.
3. Configure and test your project's Firestore access rules before using
   the app, as described below.
4. Connect a device or start an emulator, then run:

   ```sh
   flutter run
   ```

   Use a test email address and synthetic transactions when trying the app.

## Data and security

Transactions are stored at `users/{uid}/cashFlows/{transactionId}`.
The app scopes its Firestore queries to the current user's UID. The email
verification gate is part of the UI; server-side authorization must still
be enforced by Firestore Security Rules.

The repository does not include deployed Firestore rules. In a development
project, restrict access to authenticated, email-verified users and only
their own UID's transactions, deny other access, and verify that a second
account cannot read or modify another user's records. See
[Firestore Security Rules](https://firebase.google.com/docs/firestore/security/rules-conditions)
for details. Never use real income or giving records as fixtures or screenshots.

## Quality checks

```sh
flutter analyze
flutter test
```

The existing unit tests cover transaction serialization and Hebrew month
ordering, including both Adars in a leap year. They do not require connecting
to a live Firebase project. Firebase authorization and the complete mobile
workflow require separate testing.


# Smart Home

A Flutter-based smart home application with Firebase backend services and Cloud Functions.

## Overview

This repository includes:

- `lib/`: Flutter application source code
- `functions/`: Firebase Cloud Functions for the default codebase
- `smarthome-functions/`: Additional Firebase Cloud Functions for a second codebase
- `firebase.json`: Firebase project configuration for Firestore, Functions, and Auth
- `firestore.rules` / `firestore.indexes.json`: Firestore security rules and indexes
- Platform folders: `android/`, `ios/`, `macos/`, `linux/`, `windows/`, `web/`

## Requirements

- Flutter SDK
- Dart SDK (bundled with Flutter)
- Firebase CLI
- Node.js (compatible with Node 24 for functions)
- Android Studio / Xcode / platform-specific build support as needed

## Setup

1. Clone the repository:
   ```bash
   git clone <repo-url>
   cd smarthome
   ```

2. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```

3. Install Firebase Functions dependencies:
   ```bash
   cd functions
   npm install
   cd ../smarthome-functions
   npm install
   cd ..
   ```

4. Authenticate with Firebase:
   ```bash
   firebase login
   firebase use <project-id>
   ```

## Development

### Run the Flutter app

From the repository root:

```bash
flutter run
```

### Run Firebase Functions locally

For the default functions codebase:

```bash
cd functions
npm run serve
```

For the secondary functions codebase:

```bash
cd smarthome-functions
npm run serve
```

## Linting

### Functions linting

Default functions codebase:

```bash
npm --prefix functions run lint
```

Secondary functions codebase:

```bash
npm --prefix smarthome-functions run lint
```

### Flutter linting

Use Flutter analyzer:

```bash
flutter analyze
```

## Deployment

Deploy the app and backend with Firebase:

```bash
firebase deploy
```

The root `firebase.json` file includes `predeploy` hooks for both `functions/` and `smarthome-functions/`.

## Notes

- Keep API keys and service credentials out of version control.
- Verify that `google-services.json` and platform-specific Firebase configuration are correct for the target environment.
- The project uses a split functions setup: one default codebase and one named `smarthome-functions`.

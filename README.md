# Cafe Manager Lite

Cafe Manager Lite is a Flutter application for small cafes to manage menu items, orders, stock, and basic reports. It targets Android, iOS, Web, Windows, macOS, and Linux using a single codebase.

## Features
- Home dashboard with quick actions
- Menu management (add, edit, delete items)
- Order creation and tracking
- Stock overview
- Basic reports
- Onboarding and splash screens

## Tech Stack
- Flutter (Dart)
- Local persistence (see `lib/core/database`)
- Provider/state management in `lib/shared/providers`

## Getting Started

### Prerequisites
- Flutter SDK installed and on PATH
- A device or emulator/simulator

Check your environment:
```
flutter doctor
```

### Install Dependencies
```
flutter pub get
```

### Run the App
```
flutter run
```

### Build Release APK (Android)
```
flutter build apk --release
```

### Build for Other Platforms
- iOS: `flutter build ipa` (requires macOS + Xcode)
- Web: `flutter build web`
- Windows: `flutter build windows`
- macOS: `flutter build macos`
- Linux: `flutter build linux`

## Project Structure
```
lib/
  core/
    constants/        # App-wide constants
    database/         # Data layer and helpers
    services/         # Shared services
    widgets/          # Reusable widgets
  features/
    home/             # Home dashboard
    menu/             # Menu screens
    onboarding/       # Onboarding flow
    orders/           # Order flow
    reports/          # Reports screen
    splash/           # Splash screen
    stock/            # Stock screens
  shared/
    providers/        # State management
  main.dart           # App entrypoint
```

## Development Tips
- Use `flutter pub run build_runner watch` if you add code-generation (not required by default).
- Keep secrets, keystores, and build artifacts out of git using a proper `.gitignore`.

## Contributing
Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

## License
This project is provided as-is. Add a license if you plan to distribute.

# cafe_manager_lite

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

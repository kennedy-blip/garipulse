# GariPulse
PSV Trip Turnaround, Fuel-Stage & Crew Settlement OS. Built entirely in Dart and Flutter.

## Run
```bash
flutter pub get
flutter run
```

## Vercel WebAssembly
```bash
flutter build web --wasm --release
```
Deploy `build/web` as the Vercel output directory. Vercel's build environment must have Flutter installed if it runs the build itself; alternatively build with the included GitHub Actions workflow and deploy the generated artifact. The included rewrite supports Flutter web deep links.

## Android
```bash
flutter build apk --release
```
APK output: `build/app/outputs/flutter-apk/app-release.apk`. GitHub Actions uploads this as `garipulse-android-apk`. To enable the in-app APK download, publish the binary at `/downloads/garipulse.apk` alongside the web build.

## Offline and permissions
Vehicle, trip and settlement data are stored in the current device/browser profile with SharedPreferences. No cloud sync is configured. Admin has export and destructive controls; Field Staff cannot delete historical trips or clear local data.

## Fuel model
The estimator uses transparent baseline L/100 km rates and load/road multipliers in `lib/fleet/fuel_engine.dart`. These are planning estimates, not measured fuel telemetry; calibrate them against actual fuel fills and vehicle performance before operational use.

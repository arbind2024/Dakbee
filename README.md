# daakbee

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

## Google location search

Pickup and drop location search uses the Google Maps Geocoding API. On Android,
the app reads the key from the `com.google.android.geo.API_KEY` metadata entry
in `android/app/src/main/AndroidManifest.xml`. For other platforms, provide a
build-time key:

```powershell
flutter run --dart-define=GOOGLE_MAPS_API_KEY=<your-key>
```

Enable the Geocoding API for the key and restrict it to this app's platforms
and required APIs. Client-side keys are included in the app binary, so apply
Google Cloud API and application restrictions.

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

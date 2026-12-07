# MMR Flutter app

Flutter app for 3D and T-shirt printing services and products.

## Run locally

Use Flutter 3.50.0 stable with Dart 3.14.0 or a compatible newer version. From the project directory, run the following commands to open the app in Chrome.

```powershell
flutter pub get
flutter run -d chrome
```

For Android, start an emulator or connect a device with USB debugging enabled. Run `flutter devices` to find its ID, then run `flutter run -d <device-id>`. iOS builds require macOS and Xcode.

The app opens on Home and has a floating bar for Home, Print, and Designs. The circular button opens Messages. Sample designs and the Campus tee order are included for the preview. File selections and message drafts live in the current session.

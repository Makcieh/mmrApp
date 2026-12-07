# MMR Flutter app

Flutter app for 3D and T-shirt printing services and products.

## Run locally

Use Flutter 3.50.0 stable with Dart 3.14.0 or a compatible newer version. From the project directory, run the following commands to open the app in Chrome.

```powershell
flutter pub get
flutter run -d chrome
```

For Android, start an emulator or connect a device with USB debugging enabled. Run `flutter devices` to find its ID, then run `flutter run -d <device-id>`. iOS builds require macOS and Xcode.

The app opens on Home and has a floating bar for Home, Print, and Designs. The circular button opens Messages. With the default configuration, Messages shows a sample conversation and keeps drafts in the current session.

## Connect customer messaging

1. Create a Supabase project. In its SQL Editor, run [the messaging migration](supabase/migrations/202612070001_messaging.sql) once. It creates customer conversations, database-enforced access rules, and the Realtime publication entries.
2. In Supabase Authentication, enable email and password sign-up. If email confirmation is enabled, configure the site's confirmation URL and email delivery in the project settings. Customers can confirm in their browser and return to the app to sign in.
3. Copy the project URL and **publishable key** from the Supabase Connect panel. Keep the secret and service-role keys out of Flutter and source control. From PowerShell, use the same project URL and publishable key on each app install that will share the inbox.

   ```powershell
   flutter run -d chrome --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

   For an Android device, use its device ID instead of `chrome`. Pass the same two definitions when building a release.

4. Create your shop account in the app. Find the account's user ID in Supabase Authentication → Users, then run this in the project's SQL Editor to grant access to the admin inbox.

   ```sql
   insert into private.mmr_admins (user_id)
   values ('YOUR_ADMIN_USER_UUID')
   on conflict do nothing;
   ```

5. Sign in again with the shop account and open Messages. It opens **Admin inbox**. Sign in with a separate customer account in another browser profile or device, send a message, and reply from the admin inbox to verify both directions.

Customers can read and send text in their own shop conversation. Admins can read and reply to customer conversations. The chat shows the latest 100 messages per conversation. The sample file attachment control is available in the unconfigured preview. Live messaging currently supports text.

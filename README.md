# dojo_desk_app

Flutter app for DojoDesk.

## Run With Supabase

The app reads Supabase configuration from Dart defines.

```sh
flutter run \
  --dart-define=SUPABASE_URL=https://mlgmhwraaijqcuvufkur.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=REPLACE_WITH_SUPABASE_PUBLISHABLE_KEY
```

In VS Code, use the `DojoDesk (Supabase)` launch configuration and replace
`REPLACE_WITH_SUPABASE_PUBLISHABLE_KEY` with the publishable key from the
Supabase dashboard.

## Supabase Password Recovery

Forgot-password emails redirect back into the app with:

```text
com.dojodesk.app://reset-password
```

Add that URL to Supabase Dashboard -> Authentication -> URL Configuration ->
Additional Redirect URLs. Override it per environment with:

```sh
--dart-define=SUPABASE_PASSWORD_RECOVERY_REDIRECT_URL=your.scheme://reset-password
```
# DojoDesk

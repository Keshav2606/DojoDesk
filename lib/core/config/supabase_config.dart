import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  const SupabaseConfig._();

  static const url = /*String.fromEnvironment('SUPABASE_URL') ?? */
      "https://mlgmhwraaijqcuvufkur.supabase.co";
  static const passwordRecoveryRedirectUrl = String.fromEnvironment(
    'SUPABASE_PASSWORD_RECOVERY_REDIRECT_URL',
    defaultValue: 'com.dojodesk.app://reset-password',
  );
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: /* String.fromEnvironment('SUPABASE_ANON_KEY') ?? */
        "sb_publishable_j2P_HBSq2uoHcldKyyKv6g_p2PiAxWt",
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}

class SupabaseBootstrap {
  const SupabaseBootstrap._();

  static Future<void> initializeIfConfigured() async {
    if (!SupabaseConfig.isConfigured) return;

    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }
}

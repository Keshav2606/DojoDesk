import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/academy_summary.dart';

class AcademyRepository {
  const AcademyRepository(this._client);

  final SupabaseClient? _client;

  Future<AcademySummary?> fetchCurrentAcademy() async {
    final client = _requireClient();
    final user = client.auth.currentUser;
    final userId = user?.id;
    if (userId == null) return null;

    final membership = await client
        .from('academy_users')
        .select('academy_id,role')
        .eq('user_id', userId)
        .eq('is_active', true)
        .order('created_at')
        .limit(1)
        .maybeSingle();

    if (membership == null) return null;

    final academyId = membership['academy_id'] as String?;
    final role = membership['role'] as String?;
    if (academyId == null || role == null) {
      throw const AuthException('Unable to load academy details.');
    }

    final academy = await client
        .from('academies')
        .select('id,name,email,phone,address')
        .eq('id', academyId)
        .single();

    final profile = await client
        .from('profiles')
        .select('full_name,phone,photo_url')
        .eq('id', userId)
        .maybeSingle();

    return AcademySummary(
      id: academy['id'] as String,
      name: academy['name'] as String,
      role: role,
      email: academy['email'] as String?,
      phone: academy['phone'] as String?,
      address: academy['address'] as String?,
      userFullName: profile?['full_name'] as String?,
      userEmail: user?.email,
      userPhone: profile?['phone'] as String?,
      userPhotoUrl: profile?['photo_url'] as String?,
    );
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw const AuthException(
        'Supabase is not configured. Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define.',
      );
    }
    return client;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/supabase_providers.dart';
import '../../auth/controllers/auth_controller.dart';
import '../data/academy_repository.dart';
import '../models/academy_summary.dart';

final academyRepositoryProvider = Provider<AcademyRepository>((ref) {
  return AcademyRepository(ref.watch(supabaseClientProvider));
});

final currentAcademyControllerProvider =
    AsyncNotifierProvider<CurrentAcademyController, AcademySummary?>(
      CurrentAcademyController.new,
    );

class CurrentAcademyController extends AsyncNotifier<AcademySummary?> {
  @override
  Future<AcademySummary?> build() {
    ref.watch(authControllerProvider.select((state) => state.session?.user.id));
    return ref.watch(academyRepositoryProvider).fetchCurrentAcademy();
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(academyRepositoryProvider).fetchCurrentAcademy(),
    );
  }
}

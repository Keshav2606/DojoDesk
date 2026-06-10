import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/supabase_providers.dart';
import '../data/dojo_fees_repository.dart';
import '../models/fee_models.dart';

final dojoFeesRepositoryProvider = Provider<DojoFeesRepository>((ref) {
  return DojoFeesRepository(ref.watch(supabaseClientProvider));
});

final dojoFeesControllerProvider =
    AsyncNotifierProvider<DojoFeesController, FeeData>(DojoFeesController.new);

class DojoFeesController extends AsyncNotifier<FeeData> {
  @override
  Future<FeeData> build() {
    return ref.watch(dojoFeesRepositoryProvider).loadFeeData();
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(dojoFeesRepositoryProvider).loadFeeData(),
    );
  }

  Future<bool> collectFee(CollectFeeInput input) async {
    final previous = state.asData?.value;
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(dojoFeesRepositoryProvider);
      await repository.collectFee(input);
      return repository.loadFeeData();
    });
    state = result.hasError && previous != null ? AsyncData(previous) : result;
    return !result.hasError;
  }
}

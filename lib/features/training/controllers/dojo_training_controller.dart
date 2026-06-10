import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/supabase_providers.dart';
import '../data/dojo_training_repository.dart';
import '../models/training_models.dart';

final dojoTrainingRepositoryProvider = Provider<DojoTrainingRepository>((ref) {
  return DojoTrainingRepository(ref.watch(supabaseClientProvider));
});

final dojoTrainingControllerProvider =
    AsyncNotifierProvider<DojoTrainingController, TrainingData>(
      DojoTrainingController.new,
    );

class DojoTrainingController extends AsyncNotifier<TrainingData> {
  @override
  Future<TrainingData> build() {
    return ref.watch(dojoTrainingRepositoryProvider).loadTrainingData();
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(dojoTrainingRepositoryProvider).loadTrainingData(),
    );
  }

  Future<bool> createBatch(CreateBatchInput input) async {
    final previous = state.asData?.value;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(dojoTrainingRepositoryProvider);
      await repository.createBatch(input);
      return repository.loadTrainingData();
    });
    state = result.hasError && previous != null ? AsyncData(previous) : result;
    return !result.hasError;
  }

  Future<bool> createStudent(CreateStudentInput input) async {
    final previous = state.asData?.value;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(dojoTrainingRepositoryProvider);
      await repository.createStudent(input);
      return repository.loadTrainingData();
    });
    state = result.hasError && previous != null ? AsyncData(previous) : result;
    return !result.hasError;
  }

  Future<bool> saveAttendance(SaveAttendanceInput input) async {
    final result = await AsyncValue.guard(
      () => ref.read(dojoTrainingRepositoryProvider).saveAttendance(input),
    );
    return !result.hasError;
  }

  Future<Map<String, String>> loadAttendanceMarks({
    required String batchId,
    required DateTime sessionDate,
  }) {
    return ref
        .read(dojoTrainingRepositoryProvider)
        .loadAttendanceMarks(batchId: batchId, sessionDate: sessionDate);
  }
}

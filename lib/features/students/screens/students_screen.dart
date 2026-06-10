import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_state.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../../training/controllers/dojo_training_controller.dart';
import '../../training/models/training_models.dart';
import '../widgets/students_list_widgets.dart';

class StudentsScreen extends ConsumerStatefulWidget {
  const StudentsScreen({super.key});

  @override
  ConsumerState<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends ConsumerState<StudentsScreen> {
  static const _beltFilters = <String>[
    'All Belts',
    'White',
    'Yellow',
    'Orange',
    'Green',
    'Blue',
    'Brown',
    'Black',
  ];

  final _searchController = TextEditingController();
  int _selectedBatchIndex = 0;
  int _selectedBeltIndex = 0;
  bool _pendingCreateStudentSheet = false;
  bool _isCreateStudentSheetScheduled = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(addStudentFormIntentProvider, (previous, next) {
      if (previous == next) return;
      _pendingCreateStudentSheet = true;
      final data = ref.read(dojoTrainingControllerProvider).asData?.value;
      if (data != null) {
        _scheduleCreateStudentSheet(data.batches);
      }
    });

    final trainingState = ref.watch(dojoTrainingControllerProvider);
    final trainingData = trainingState.asData?.value;
    if (_pendingCreateStudentSheet && trainingData != null) {
      _scheduleCreateStudentSheet(trainingData.batches);
    }
    final batchFilters = [
      'All Batches',
      ...?trainingData?.batches.map((batch) => batch.name),
    ];
    final selectedBatchIndex = _validFilterIndex(
      _selectedBatchIndex,
      batchFilters.length,
    );
    final selectedBeltIndex = _validFilterIndex(
      _selectedBeltIndex,
      _beltFilters.length,
    );
    final filteredStudents = trainingData == null
        ? const <TrainingStudent>[]
        : _filterStudents(
            trainingData.students,
            batchFilters,
            selectedBatchIndex,
            selectedBeltIndex,
          );
    final hasActiveFilters =
        _searchController.text.trim().isNotEmpty ||
        selectedBatchIndex > 0 ||
        selectedBeltIndex > 0;

    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: trainingData == null
            ? null
            : () => _showCreateStudentSheet(context, trainingData.batches),
        mini: true,
        backgroundColor: DojoHomeColors.red,
        foregroundColor: DojoHomeColors.text,
        elevation: 8,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 24),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(dojoTrainingControllerProvider.notifier).reload(),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 86),
                    sliver: SliverList.list(
                      children: [
                        const StudentListHeader(),
                        const SizedBox(height: 18),
                        StudentSearchField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          onClear: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        StudentFilterRow(
                          filters: batchFilters,
                          selectedIndex: selectedBatchIndex,
                          onSelected: (index) =>
                              setState(() => _selectedBatchIndex = index),
                        ),
                        const SizedBox(height: 10),
                        StudentFilterRow(
                          filters: _beltFilters,
                          selectedIndex: selectedBeltIndex,
                          onSelected: (index) =>
                              setState(() => _selectedBeltIndex = index),
                          isBeltRow: true,
                        ),
                        const SizedBox(height: 14),
                        _StudentsBody(
                          trainingState: trainingState,
                          students: filteredStudents,
                          hasActiveFilters: hasActiveFilters,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _validFilterIndex(int index, int itemCount) {
    if (itemCount == 0 || index < 0 || index >= itemCount) return 0;
    return index;
  }

  List<TrainingStudent> _filterStudents(
    List<TrainingStudent> students,
    List<String> batchFilters,
    int selectedBatchIndex,
    int selectedBeltIndex,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    final selectedBatch = selectedBatchIndex == 0
        ? null
        : batchFilters[selectedBatchIndex].toLowerCase();
    final selectedBelt = selectedBeltIndex == 0
        ? null
        : _beltFilters[selectedBeltIndex].toLowerCase();

    return students.where((student) {
      final matchesBatch =
          selectedBatch == null ||
          student.batchName.toLowerCase() == selectedBatch;
      final matchesBelt =
          selectedBelt == null ||
          student.currentBelt.toLowerCase() == selectedBelt;
      final matchesSearch =
          query.isEmpty ||
          student.fullName.toLowerCase().contains(query) ||
          student.studentCode.toLowerCase().contains(query) ||
          student.batchName.toLowerCase().contains(query) ||
          student.currentBelt.toLowerCase().contains(query) ||
          student.status.toLowerCase().contains(query) ||
          (student.guardianPhone?.toLowerCase().contains(query) ?? false);

      return matchesBatch && matchesBelt && matchesSearch;
    }).toList();
  }

  Future<void> _showCreateStudentSheet(
    BuildContext context,
    List<TrainingBatch> batches,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DojoHomeColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CreateStudentSheet(batches: batches),
    );

    if (!mounted || created != true) return;

    messenger.showSnackBar(
      const SnackBar(content: Text('Student created and linked to batch.')),
    );
  }

  void _scheduleCreateStudentSheet(List<TrainingBatch> batches) {
    if (_isCreateStudentSheetScheduled) return;

    _isCreateStudentSheetScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      _pendingCreateStudentSheet = false;
      _isCreateStudentSheetScheduled = false;
      await _showCreateStudentSheet(context, batches);
    });
  }
}

class _StudentsBody extends StatelessWidget {
  const _StudentsBody({
    required this.trainingState,
    required this.students,
    required this.hasActiveFilters,
  });

  final AsyncValue<TrainingData> trainingState;
  final List<TrainingStudent> students;
  final bool hasActiveFilters;

  @override
  Widget build(BuildContext context) {
    return trainingState.when(
      loading: () => const _CenteredPanel(
        icon: Icons.hourglass_top_rounded,
        message: 'Loading students...',
      ),
      error: (error, _) =>
          _CenteredPanel(icon: Icons.error_outline, message: error.toString()),
      data: (data) {
        if (data.students.isEmpty) {
          return const _CenteredPanel(
            icon: Icons.person_add_alt_1_outlined,
            message: 'No students yet. Use + to register your first student.',
          );
        }

        if (students.isEmpty) {
          return _CenteredPanel(
            icon: Icons.manage_search_rounded,
            message: hasActiveFilters
                ? 'No students match your search or selected filters.'
                : 'No students yet. Use + to register your first student.',
          );
        }

        return Column(
          children: [
            for (final student in students) ...[
              StudentWarriorCard(student: student),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

class _CreateStudentSheet extends ConsumerStatefulWidget {
  const _CreateStudentSheet({required this.batches});

  final List<TrainingBatch> batches;

  @override
  ConsumerState<_CreateStudentSheet> createState() =>
      _CreateStudentSheetState();
}

class _CreateStudentSheetState extends ConsumerState<_CreateStudentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _selectedBatchId;
  String _selectedBelt = 'white';

  @override
  void initState() {
    super.initState();
    _selectedBatchId = widget.batches.firstOrNull?.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(dojoTrainingControllerProvider).isLoading;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 18, 18, bottomInset + 18),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create Student',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: DojoHomeColors.text,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Students must be linked to one active batch.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: DojoHomeColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: DojoHomeColors.text),
                decoration: const InputDecoration(
                  labelText: 'Student full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Student name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _codeController,
                style: const TextStyle(color: DojoHomeColors.text),
                decoration: const InputDecoration(
                  labelText: 'Student code (optional)',
                  prefixIcon: Icon(Icons.tag_outlined),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedBatchId,
                decoration: const InputDecoration(
                  labelText: 'Batch',
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                dropdownColor: DojoHomeColors.card,
                items: [
                  for (final batch in widget.batches)
                    DropdownMenuItem(value: batch.id, child: Text(batch.name)),
                ],
                onChanged: isSaving
                    ? null
                    : (value) => setState(() => _selectedBatchId = value),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Create or select a batch first';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedBelt,
                decoration: const InputDecoration(
                  labelText: 'Current belt',
                  prefixIcon: Icon(Icons.military_tech_outlined),
                ),
                dropdownColor: DojoHomeColors.card,
                items: [
                  for (final belt in beltLevels)
                    DropdownMenuItem(
                      value: belt,
                      child: Text('${displayBelt(belt)} Belt'),
                    ),
                ],
                onChanged: isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _selectedBelt = value);
                        }
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: DojoHomeColors.text),
                decoration: const InputDecoration(
                  labelText: 'Guardian phone (optional)',
                  prefixIcon: Icon(Icons.call_outlined),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : _submit,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(isSaving ? 'Saving...' : 'Create Student'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(dojoTrainingControllerProvider.notifier)
        .createStudent(
          CreateStudentInput(
            fullName: _nameController.text,
            studentCode: _codeController.text,
            guardianPhone: _phoneController.text,
            currentBelt: _selectedBelt,
            batchId: _selectedBatchId!,
          ),
        );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Unable to create student.')));
  }
}

class _CenteredPanel extends StatelessWidget {
  const _CenteredPanel({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return DojoHomeCard(
      child: Column(
        children: [
          Icon(icon, color: DojoHomeColors.gold, size: 28),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: DojoHomeColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

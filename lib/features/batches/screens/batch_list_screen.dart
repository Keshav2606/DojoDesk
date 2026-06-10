import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/dojo_components.dart';
import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../../training/controllers/dojo_training_controller.dart';
import '../../training/models/training_models.dart';

class BatchListScreen extends ConsumerStatefulWidget {
  const BatchListScreen({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  ConsumerState<BatchListScreen> createState() => _BatchListScreenState();
}

class _BatchListScreenState extends ConsumerState<BatchListScreen> {
  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(dojoTrainingControllerProvider);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Training Batches',
          subtitle:
              'Create batch schedules with time, duration, and training days.',
        ),
        const SizedBox(height: 12),
        _BatchList(trainingState: trainingState),
      ],
    );

    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateBatchSheet,
        mini: true,
        backgroundColor: DojoHomeColors.red,
        foregroundColor: DojoHomeColors.text,
        elevation: 8,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 24),
      ),
      body: AppScaffold(
        title: widget.showHeader ? 'Batch Management' : 'More',
        child: content,
      ),
    );
  }

  Future<void> _showCreateBatchSheet() async {
    final messenger = ScaffoldMessenger.of(context);
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DojoHomeColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _CreateBatchSheet(),
    );

    if (!mounted || created != true) return;

    messenger.showSnackBar(
      const SnackBar(content: Text('Training batch created.')),
    );
  }
}

class _BatchList extends StatelessWidget {
  const _BatchList({required this.trainingState});

  final AsyncValue<TrainingData> trainingState;

  @override
  Widget build(BuildContext context) {
    return trainingState.when(
      loading: () => const _BatchMessage(
        icon: Icons.hourglass_top_rounded,
        message: 'Loading batches...',
      ),
      error: (error, _) =>
          _BatchMessage(icon: Icons.error_outline, message: error.toString()),
      data: (data) {
        if (data.batches.isEmpty) {
          return const _BatchMessage(
            icon: Icons.calendar_month_outlined,
            message:
                'No batches yet. Use + to create your first training batch.',
          );
        }

        return Column(
          children: [
            for (final batch in data.batches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 32),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                batch.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text('${batch.timeLabel} • ${batch.daysLabel}'),
                              const SizedBox(height: 4),
                              Text(
                                '${batch.durationMinutes} min'
                                '${batch.description == null ? '' : ' • ${batch.description}'}',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Chip(label: Text('${batch.studentCount} students')),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CreateBatchSheet extends ConsumerStatefulWidget {
  const _CreateBatchSheet();

  @override
  ConsumerState<_CreateBatchSheet> createState() => _CreateBatchSheetState();
}

class _CreateBatchSheetState extends ConsumerState<_CreateBatchSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController(text: '60');

  TimeOfDay _startTime = const TimeOfDay(hour: 18, minute: 0);
  Set<int> _selectedDays = {...mwfDays};

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(dojoTrainingControllerProvider).isLoading;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 10, 18, bottomInset + 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: DojoHomeColors.muted.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const GlowIcon(
                  icon: Icons.calendar_month_outlined,
                  color: DojoHomeColors.gold,
                  background: DojoHomeColors.goldWash,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Batch',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: DojoHomeColors.text,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Set timing, duration, and repeat days.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DojoHomeColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: DojoHomeColors.text),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SchedulePreview(
              selectedDays: _selectedDays,
              startTime: _startTime,
              durationText: _durationController.text,
            ),
            const SizedBox(height: 18),
            AnimatedBuilder(
              animation: _durationController,
              builder: (context, _) {
                return _BatchForm(
                  formKey: _formKey,
                  nameController: _nameController,
                  descriptionController: _descriptionController,
                  durationController: _durationController,
                  startTime: _startTime,
                  selectedDays: _selectedDays,
                  isSaving: isSaving,
                  onPickStartTime: _pickStartTime,
                  onPresetDays: (days) =>
                      setState(() => _selectedDays = {...days}),
                  onToggleDay: _toggleDay,
                  onSubmit: _saveBatch,
                  onCancel: () => Navigator.of(context).pop(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  int get _durationMinutes {
    final duration = int.tryParse(_durationController.text.trim());
    return duration == null || duration <= 0 ? 60 : duration;
  }

  Future<void> _pickStartTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (selected != null) {
      setState(() => _startTime = selected);
    }
  }

  void _toggleDay(int day) {
    setState(() {
      final next = {..._selectedDays};
      if (next.contains(day)) {
        next.remove(day);
      } else {
        next.add(day);
      }
      _selectedDays = next;
    });
  }

  Future<void> _saveBatch() async {
    if (_selectedDays.isEmpty || !_formKey.currentState!.validate()) return;

    final success = await ref
        .read(dojoTrainingControllerProvider.notifier)
        .createBatch(
          CreateBatchInput(
            name: _nameController.text,
            description: _descriptionController.text,
            dayIndexes: _selectedDays.toList(),
            startTime: _startTime,
            durationMinutes: _durationMinutes,
          ),
        );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to create training batch.')),
    );
  }
}

class _SchedulePreview extends StatelessWidget {
  const _SchedulePreview({
    required this.selectedDays,
    required this.startTime,
    required this.durationText,
  });

  final Set<int> selectedDays;
  final TimeOfDay startTime;
  final String durationText;

  @override
  Widget build(BuildContext context) {
    final duration = int.tryParse(durationText.trim());
    final durationMinutes = duration == null || duration <= 0 ? 60 : duration;
    final input = CreateBatchInput(
      name: '',
      dayIndexes: selectedDays.toList(),
      startTime: startTime,
      durationMinutes: durationMinutes,
    );
    final daysLabel = selectedDays.isEmpty
        ? 'Choose days'
        : formatBatchDays(selectedDays.toList());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DojoHomeColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DojoHomeColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_available_outlined,
            color: DojoHomeColors.gold,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$daysLabel • ${formatTimeOfDay(startTime)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: DojoHomeColors.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$durationMinutes min class, ends ${formatTimeOfDay(input.endTime)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: DojoHomeColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DojoHomeColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DojoHomeColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: DojoHomeColors.gold, size: 19),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: DojoHomeColors.text,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _BatchForm extends StatelessWidget {
  const _BatchForm({
    required this.formKey,
    required this.nameController,
    required this.descriptionController,
    required this.durationController,
    required this.startTime,
    required this.selectedDays,
    required this.isSaving,
    required this.onPickStartTime,
    required this.onPresetDays,
    required this.onToggleDay,
    required this.onSubmit,
    required this.onCancel,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController durationController;
  final TimeOfDay startTime;
  final Set<int> selectedDays;
  final bool isSaving;
  final VoidCallback onPickStartTime;
  final ValueChanged<List<int>> onPresetDays;
  final ValueChanged<int> onToggleDay;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormSection(
            icon: Icons.badge_outlined,
            title: 'Batch Details',
            child: Column(
              children: [
                TextFormField(
                  controller: nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Batch name',
                    hintText: 'Evening Kumite Batch',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Batch name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Focus / description',
                    hintText: 'Kumite drills, sparring, competition prep',
                    prefixIcon: Icon(Icons.sports_martial_arts),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _FormSection(
            icon: Icons.schedule_outlined,
            title: 'Schedule',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useStacked = constraints.maxWidth < 420;
                    final timeButton = _ScheduleActionButton(
                      icon: Icons.access_time_outlined,
                      label: 'Start Time',
                      value: formatTimeOfDay(startTime),
                      onPressed: isSaving ? null : onPickStartTime,
                    );
                    final durationField = TextFormField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Duration',
                        suffixText: 'min',
                        prefixIcon: Icon(Icons.timer_outlined),
                      ),
                      validator: (value) {
                        final duration = int.tryParse(value?.trim() ?? '');
                        if (duration == null || duration <= 0) {
                          return 'Enter minutes';
                        }
                        if (duration > 240) {
                          return 'Max 240 minutes';
                        }
                        return null;
                      },
                    );

                    if (useStacked) {
                      return Column(
                        children: [
                          timeButton,
                          const SizedBox(height: 12),
                          durationField,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: timeButton),
                        const SizedBox(width: 12),
                        Expanded(child: durationField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Quick presets',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: DojoHomeColors.muted,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      avatar: const Icon(Icons.bolt_outlined, size: 17),
                      label: const Text('MWF'),
                      selected: _sameSelection(selectedDays, mwfDays),
                      onSelected: isSaving
                          ? null
                          : (_) => onPresetDays(mwfDays),
                    ),
                    ChoiceChip(
                      avatar: const Icon(Icons.bolt_outlined, size: 17),
                      label: const Text('TTS'),
                      selected: _sameSelection(selectedDays, ttsDays),
                      onSelected: isSaving
                          ? null
                          : (_) => onPresetDays(ttsDays),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Training days',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: DojoHomeColors.muted,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final day in batchDays)
                      FilterChip(
                        label: Text(day.longLabel),
                        selected: selectedDays.contains(day.index),
                        onSelected: isSaving
                            ? null
                            : (_) => onToggleDay(day.index),
                      ),
                  ],
                ),
                if (selectedDays.isEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Select at least one training day.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isSaving ? null : onCancel,
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isSaving || selectedDays.isEmpty ? null : onSubmit,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(isSaving ? 'Saving...' : 'Save Batch'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleActionButton extends StatelessWidget {
  const _ScheduleActionButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: DojoHomeColors.text,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _BatchMessage extends StatelessWidget {
  const _BatchMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

bool _sameSelection(Set<int> selectedDays, List<int> preset) {
  if (selectedDays.length != preset.length) return false;
  return preset.every(selectedDays.contains);
}

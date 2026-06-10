import 'package:flutter/material.dart';

import '../../../core/data/mock_dojo_data.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dojo_components.dart';

class BeltExamsScreen extends StatelessWidget {
  const BeltExamsScreen({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final content = DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          TabBar(
            tabs: [
              Tab(text: 'Upcoming Exams'),
              Tab(text: 'Evaluate'),
            ],
          ),
          SizedBox(
            height: 760,
            child: TabBarView(
              children: [_UpcomingExamsTab(), _EvaluationTab()],
            ),
          ),
        ],
      ),
    );

    return AppScaffold(
      title: showHeader ? 'Belt Examination' : 'More',
      subtitle: showHeader
          ? 'Kyu promotion, Sensei remarks, and structured evaluation.'
          : null,
      child: content,
    );
  }
}

class _UpcomingExamsTab extends StatelessWidget {
  const _UpcomingExamsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 16),
      children: [
        for (final exam in mockExams)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.military_tech_outlined, size: 34),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exam.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text('${exam.date} • ${exam.batch}'),
                          Text(
                            '${exam.students} students ready for Kyu Promotion',
                          ),
                        ],
                      ),
                    ),
                    BeltBadge(belt: exam.targetBelt),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        EmptyStateWidget(
          icon: Icons.event_available_outlined,
          message:
              'Schedule the next Kyu promotion with clear criteria and a disciplined evaluation flow.',
          action: DojoPrimaryButton(
            label: 'Create Exam',
            icon: Icons.add,
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _EvaluationTab extends StatelessWidget {
  const _EvaluationTab();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DojoColors>()!;
    return ListView(
      padding: const EdgeInsets.only(top: 16),
      children: [
        const SectionHeader(
          title: 'Dojo Discipline Evaluation',
          subtitle:
              'Evaluate Kihon, Kata, Kumite, Discipline, remarks, result, and promoted belt.',
        ),
        const SizedBox(height: 14),
        StudentCard(student: mockStudents.first),
        const SizedBox(height: 16),
        ...const [
          _ScoreSlider(label: 'Kihon', value: 8.5),
          _ScoreSlider(label: 'Kata', value: 8.0),
          _ScoreSlider(label: 'Kumite', value: 7.5),
          _ScoreSlider(label: 'Discipline', value: 9.0),
        ],
        const SizedBox(height: 10),
        TextField(
          minLines: 3,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: 'Sensei Remarks',
            hintText: 'Add respectful guidance for the student journey',
            alignLabelWithHint: true,
            prefixIcon: Icon(Icons.edit_note_outlined, color: colors.crimson),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const [
            BeltBadge(belt: 'White'),
            BeltBadge(belt: 'Yellow'),
            BeltBadge(belt: 'Orange'),
            BeltBadge(belt: 'Green'),
            BeltBadge(belt: 'Blue'),
            BeltBadge(belt: 'Brown'),
            BeltBadge(belt: 'Black'),
          ],
        ),
        const SizedBox(height: 18),
        DojoPrimaryButton(
          label: 'Save Belt Examination Result',
          icon: Icons.workspace_premium_outlined,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _ScoreSlider extends StatelessWidget {
  const _ScoreSlider({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text('${value.toStringAsFixed(1)} / 10'),
                ],
              ),
              Slider(value: value, max: 10, divisions: 20, onChanged: (_) {}),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/data/mock_dojo_data.dart';
import '../../../core/widgets/dojo_components.dart';

class BatchListScreen extends StatelessWidget {
  const BatchListScreen({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Training Batches',
          subtitle:
              'Schedule, assigned Sensei or Senpai, and student strength.',
        ),
        const SizedBox(height: 12),
        for (final batch in mockBatches)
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
                          Text('${batch.time} • ${batch.days}'),
                          const SizedBox(height: 4),
                          Text('${batch.assignedLead} • ${batch.focus}'),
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
        const SizedBox(height: 12),
        const SectionHeader(title: 'Add / Edit Batch'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: const [
            SizedBox(
              width: 320,
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Batch name',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
            ),
            SizedBox(
              width: 220,
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Time',
                  prefixIcon: Icon(Icons.schedule_outlined),
                ),
              ),
            ),
            SizedBox(
              width: 260,
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Assigned Sensei / Senpai',
                  prefixIcon: Icon(Icons.sports_martial_arts),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        DojoPrimaryButton(
          label: 'Save Training Batch',
          icon: Icons.save_outlined,
          onPressed: () {},
        ),
      ],
    );

    if (!showHeader) {
      return AppScaffold(title: 'More', child: content);
    }
    return AppScaffold(title: 'Batch Management', child: content);
  }
}

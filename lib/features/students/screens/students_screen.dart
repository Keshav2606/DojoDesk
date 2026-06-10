import 'package:flutter/material.dart';

import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../widgets/students_list_widgets.dart';

class StudentsScreen extends StatelessWidget {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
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
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 86),
                  sliver: SliverList.list(
                    children: const [
                      StudentListHeader(),
                      SizedBox(height: 18),
                      StudentSearchField(),
                      SizedBox(height: 10),
                      StudentFilterRow(
                        filters: [
                          'All Batches',
                          'Morning Dojo',
                          'Evening Kumite',
                          'Beginner Kyu',
                        ],
                        selectedIndex: 0,
                      ),
                      SizedBox(height: 10),
                      StudentFilterRow(
                        filters: [
                          'All Belts',
                          'White',
                          'Yellow',
                          'Orange',
                          'Blue',
                          'Brown',
                          'Green',
                        ],
                        selectedIndex: 0,
                        isBeltRow: true,
                      ),
                      SizedBox(height: 14),
                      _StudentsList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudentsList extends StatelessWidget {
  const _StudentsList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final student in _students) ...[
          StudentWarriorCard(student: student),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

const _students = <StudentListItem>[
  StudentListItem(
    name: 'Aarav Mehta',
    belt: 'Yellow',
    batch: 'Morning Dojo Batch',
    attendance: 96,
    status: 'Paid',
  ),
  StudentListItem(
    name: 'Diya Sharma',
    belt: 'Blue',
    batch: 'Evening Kumite Batch',
    attendance: 88,
    status: 'Due',
  ),
  StudentListItem(
    name: 'Kabir Khan',
    belt: 'Brown',
    batch: 'Beginner Kyu Batch',
    attendance: 91,
    status: 'Overdue',
  ),
  StudentListItem(
    name: 'Meera Iyer',
    belt: 'Green',
    batch: 'Morning Dojo Batch',
    attendance: 99,
    status: 'Paid',
  ),
];

import 'package:flutter/material.dart';

import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../widgets/fees_widgets.dart';

class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 82),
                  sliver: SliverList.list(
                    children: const [
                      FinanceHeader(),
                      SizedBox(height: 18),
                      CollectionOverviewCard(),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          FinanceCountCard(
                            label: 'Paid Students',
                            value: '32',
                            icon: Icons.groups_2_outlined,
                            color: DojoHomeColors.green,
                          ),
                          SizedBox(width: 10),
                          FinanceCountCard(
                            label: 'Due Students',
                            value: '10',
                            icon: Icons.warning_amber_rounded,
                            color: DojoHomeColors.gold,
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      FinanceSectionHeader(title: 'Quick Actions'),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FinanceActionCard(
                              icon: Icons.paid_outlined,
                              title: 'Collect Fee',
                              color: DojoHomeColors.gold,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: FinanceActionCard(
                              icon: Icons.checklist_outlined,
                              title: 'View Due\nList',
                              color: Color(0xFFE0A02D),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: FinanceActionCard(
                              icon: Icons.schedule_outlined,
                              title: 'Payment\nHistory',
                              color: DojoHomeColors.muted,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      FinanceSectionHeader(title: 'Recent Payments'),
                      SizedBox(height: 10),
                      RecentPaymentTile(
                        name: 'Arjun Mehta',
                        kind: 'Monthly Fee',
                        amount: '₹2,500',
                        date: '12 Jun 2025',
                      ),
                      SizedBox(height: 9),
                      RecentPaymentTile(
                        name: 'Nisha Patel',
                        kind: 'Belt Exam Fee',
                        amount: '₹1,200',
                        date: '11 Jun 2025',
                      ),
                      SizedBox(height: 9),
                      RecentPaymentTile(
                        name: 'Kabir Singh',
                        kind: 'Monthly Fee',
                        amount: '₹2,500',
                        date: '10 Jun 2025',
                      ),
                      SizedBox(height: 9),
                      RecentPaymentTile(
                        name: 'Riya Sharma',
                        kind: 'Monthly Fee',
                        amount: '₹2,500',
                        date: '09 Jun 2025',
                      ),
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/widgets/dojo_home_widgets.dart';
import '../../training/controllers/dojo_training_controller.dart';
import '../controllers/dojo_fees_controller.dart';
import '../models/fee_models.dart';
import '../widgets/fees_widgets.dart';

class FeesScreen extends ConsumerStatefulWidget {
  const FeesScreen({super.key});

  @override
  ConsumerState<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends ConsumerState<FeesScreen> {
  int _selectedSection = 0;

  @override
  Widget build(BuildContext context) {
    final feeState = ref.watch(dojoFeesControllerProvider);
    final feeData = feeState.asData?.value;

    return Scaffold(
      backgroundColor: DojoHomeColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(dojoFeesControllerProvider.notifier).reload(),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 82),
                    sliver: SliverList.list(
                      children: [
                        const FinanceHeader(),
                        const SizedBox(height: 18),
                        feeState.when(
                          loading: () => const _FinanceStateCard(
                            icon: Icons.hourglass_top_rounded,
                            message: 'Loading fees...',
                          ),
                          error: (error, _) => _FinanceStateCard(
                            icon: Icons.error_outline,
                            message: error.toString(),
                          ),
                          data: (data) => _FeesContent(
                            data: data,
                            selectedSection: _selectedSection,
                            onSectionChanged: (section) =>
                                setState(() => _selectedSection = section),
                            onCollectFee: (invoice) =>
                                _showCollectFeeSheet(data, invoice),
                          ),
                        ),
                        if (feeData == null) const SizedBox(height: 500),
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

  Future<void> _showCollectFeeSheet(
    FeeData data, [
    DueFeeInvoice? invoice,
  ]) async {
    final messenger = ScaffoldMessenger.of(context);
    final collected = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DojoHomeColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CollectFeeSheet(data: data, invoice: invoice),
    );

    if (!mounted || collected != true) return;

    ref.invalidate(dojoTrainingControllerProvider);
    messenger.showSnackBar(
      const SnackBar(content: Text('Fee collected successfully.')),
    );
  }
}

class _FeesContent extends StatelessWidget {
  const _FeesContent({
    required this.data,
    required this.selectedSection,
    required this.onSectionChanged,
    required this.onCollectFee,
  });

  final FeeData data;
  final int selectedSection;
  final ValueChanged<int> onSectionChanged;
  final ValueChanged<DueFeeInvoice?> onCollectFee;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CollectionOverviewCard(
          collectedThisMonth: _money(data.summary.collectedThisMonth),
          pendingDues: _money(data.summary.pendingDues),
          overdueAmount: _money(data.summary.overdueAmount),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            FinanceCountCard(
              label: 'Paid Students',
              value: '${data.summary.paidStudents}',
              icon: Icons.groups_2_outlined,
              color: DojoHomeColors.green,
            ),
            const SizedBox(width: 10),
            FinanceCountCard(
              label: 'Due Students',
              value: '${data.summary.dueStudents}',
              icon: Icons.warning_amber_rounded,
              color: DojoHomeColors.gold,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const FinanceSectionHeader(title: 'Quick Actions'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FinanceActionCard(
                icon: Icons.paid_outlined,
                title: 'Collect Fee',
                color: DojoHomeColors.gold,
                onTap: () => onCollectFee(null),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FinanceActionCard(
                icon: Icons.checklist_outlined,
                title: 'View Due\nList',
                color: const Color(0xFFE0A02D),
                onTap: () => onSectionChanged(0),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FinanceActionCard(
                icon: Icons.schedule_outlined,
                title: 'Payment\nHistory',
                color: DojoHomeColors.muted,
                onTap: () => onSectionChanged(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _FinanceSectionSwitch(
          selectedSection: selectedSection,
          onChanged: onSectionChanged,
        ),
        const SizedBox(height: 12),
        if (selectedSection == 0)
          _DueList(
            invoices: data.dueInvoices,
            onCollectFee: (invoice) => onCollectFee(invoice),
          )
        else
          _PaymentHistory(payments: data.payments),
      ],
    );
  }
}

class _FinanceSectionSwitch extends StatelessWidget {
  const _FinanceSectionSwitch({
    required this.selectedSection,
    required this.onChanged,
  });

  final int selectedSection;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DojoHomeColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DojoHomeColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FinanceSectionButton(
              icon: Icons.checklist_outlined,
              label: 'Due List',
              selected: selectedSection == 0,
              onTap: () => onChanged(0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _FinanceSectionButton(
              icon: Icons.schedule_outlined,
              label: 'History',
              selected: selectedSection == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinanceSectionButton extends StatelessWidget {
  const _FinanceSectionButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DojoHomeColors.text : DojoHomeColors.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? DojoHomeColors.red.withValues(alpha: 0.92)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DueList extends StatelessWidget {
  const _DueList({required this.invoices, required this.onCollectFee});

  final List<DueFeeInvoice> invoices;
  final ValueChanged<DueFeeInvoice> onCollectFee;

  @override
  Widget build(BuildContext context) {
    if (invoices.isEmpty) {
      return const _FinanceStateCard(
        icon: Icons.verified_outlined,
        message: 'No pending dues right now.',
      );
    }

    return Column(
      children: [
        const FinanceSectionHeader(title: 'Due List'),
        const SizedBox(height: 10),
        for (final invoice in invoices) ...[
          DueFeeTile(
            name: invoice.studentName,
            kind: invoice.feeTypeName,
            invoiceNo: invoice.invoiceNo,
            amount: _money(invoice.dueAmount),
            dueDate: invoice.dueDate == null
                ? 'No due date'
                : 'Due ${_formatDate(invoice.dueDate!)}',
            isOverdue: invoice.isOverdue,
            onCollect: () => onCollectFee(invoice),
          ),
          const SizedBox(height: 9),
        ],
      ],
    );
  }
}

class _PaymentHistory extends StatelessWidget {
  const _PaymentHistory({required this.payments});

  final List<FeePaymentRecord> payments;

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return const _FinanceStateCard(
        icon: Icons.receipt_long_outlined,
        message: 'No payments recorded yet.',
      );
    }

    return Column(
      children: [
        const FinanceSectionHeader(title: 'Payment History'),
        const SizedBox(height: 10),
        for (final payment in payments) ...[
          RecentPaymentTile(
            name: payment.studentName,
            kind:
                '${payment.kind} • ${_displayPaymentMode(payment.paymentMode)}',
            amount: _money(payment.amount),
            date: _formatDate(payment.paymentDate),
          ),
          const SizedBox(height: 9),
        ],
      ],
    );
  }
}

class _CollectFeeSheet extends ConsumerStatefulWidget {
  const _CollectFeeSheet({required this.data, this.invoice});

  final FeeData data;
  final DueFeeInvoice? invoice;

  @override
  ConsumerState<_CollectFeeSheet> createState() => _CollectFeeSheetState();
}

class _CollectFeeSheetState extends ConsumerState<_CollectFeeSheet> {
  static const _directPaymentId = '__direct__';
  static const _paymentModes = <String>[
    'cash',
    'upi',
    'bank_transfer',
    'card',
    'other',
  ];

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _transactionController = TextEditingController();
  final _remarksController = TextEditingController();

  late String _selectedInvoiceId;
  String? _selectedStudentId;
  String _selectedPaymentMode = 'cash';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final invoice = widget.invoice;
    _selectedInvoiceId = invoice?.id ?? _directPaymentId;
    _selectedStudentId =
        invoice?.studentId ?? widget.data.students.firstOrNull?.id;
    _amountController.text = invoice == null
        ? ''
        : invoice.dueAmount.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transactionController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = _isSubmitting;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final selectedInvoice = _selectedInvoice;
    final isDirectPayment = selectedInvoice == null;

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
                'Collect Fee',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: DojoHomeColors.text,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isDirectPayment
                    ? 'Record a direct payment or choose a pending invoice.'
                    : 'Collect against ${selectedInvoice.invoiceNo}.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: DojoHomeColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: _selectedInvoiceId,
                decoration: const InputDecoration(
                  labelText: 'Due invoice',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
                dropdownColor: DojoHomeColors.card,
                items: [
                  const DropdownMenuItem(
                    value: _directPaymentId,
                    child: Text('Direct payment'),
                  ),
                  for (final invoice in widget.data.dueInvoices)
                    DropdownMenuItem(
                      value: invoice.id,
                      child: Text(
                        '${invoice.studentName} • ${invoice.invoiceNo}',
                      ),
                    ),
                ],
                onChanged: isSaving
                    ? null
                    : (value) {
                        if (value == null) return;
                        final invoice = _invoiceById(value);
                        setState(() {
                          _selectedInvoiceId = value;
                          if (invoice != null) {
                            _selectedStudentId = invoice.studentId;
                            _amountController.text = invoice.dueAmount
                                .toStringAsFixed(0);
                          }
                        });
                      },
              ),
              const SizedBox(height: 12),
              if (isDirectPayment)
                DropdownButtonFormField<String>(
                  initialValue: _selectedStudentId,
                  decoration: const InputDecoration(
                    labelText: 'Student',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  dropdownColor: DojoHomeColors.card,
                  items: [
                    for (final student in widget.data.students)
                      DropdownMenuItem(
                        value: student.id,
                        child: Text(student.name),
                      ),
                  ],
                  onChanged: isSaving
                      ? null
                      : (value) => setState(() => _selectedStudentId = value),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Select a student';
                    }
                    return null;
                  },
                )
              else
                TextFormField(
                  initialValue: selectedInvoice.studentName,
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Student',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                enabled: !isSaving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: (value) {
                  final amount = double.tryParse(value ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedPaymentMode,
                decoration: const InputDecoration(
                  labelText: 'Payment mode',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                dropdownColor: DojoHomeColors.card,
                items: [
                  for (final mode in _paymentModes)
                    DropdownMenuItem(
                      value: mode,
                      child: Text(_displayPaymentMode(mode)),
                    ),
                ],
                onChanged: isSaving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _selectedPaymentMode = value);
                        }
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _transactionController,
                enabled: !isSaving,
                decoration: const InputDecoration(
                  labelText: 'Transaction reference (optional)',
                  prefixIcon: Icon(Icons.tag_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _remarksController,
                enabled: !isSaving,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Remarks (optional)',
                  prefixIcon: Icon(Icons.notes_outlined),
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
                      : const Icon(Icons.paid_outlined),
                  label: Text(isSaving ? 'Saving...' : 'Collect Fee'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DueFeeInvoice? get _selectedInvoice => _invoiceById(_selectedInvoiceId);

  DueFeeInvoice? _invoiceById(String id) {
    if (id == _directPaymentId) return null;
    for (final invoice in widget.data.dueInvoices) {
      if (invoice.id == id) return invoice;
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final selectedInvoice = _selectedInvoice;
    final success = await ref
        .read(dojoFeesControllerProvider.notifier)
        .collectFee(
          CollectFeeInput(
            invoiceId: selectedInvoice?.id,
            studentId: selectedInvoice?.studentId ?? _selectedStudentId!,
            amount: double.parse(_amountController.text),
            paymentMode: _selectedPaymentMode,
            transactionRef: _transactionController.text,
            remarks: _remarksController.text,
          ),
        );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Unable to collect fee.')));
  }
}

class _FinanceStateCard extends StatelessWidget {
  const _FinanceStateCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return DojoHomeCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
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

String _money(double value) {
  final rounded = value.round();
  return '₹$rounded';
}

String _formatDate(DateTime date) {
  const months = <int, String>{
    DateTime.january: 'Jan',
    DateTime.february: 'Feb',
    DateTime.march: 'Mar',
    DateTime.april: 'Apr',
    DateTime.may: 'May',
    DateTime.june: 'Jun',
    DateTime.july: 'Jul',
    DateTime.august: 'Aug',
    DateTime.september: 'Sep',
    DateTime.october: 'Oct',
    DateTime.november: 'Nov',
    DateTime.december: 'Dec',
  };
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month]} ${date.year}';
}

String _displayPaymentMode(String mode) {
  return switch (mode) {
    'upi' => 'UPI',
    'bank_transfer' => 'Bank Transfer',
    'card' => 'Card',
    'cash' => 'Cash',
    _ => 'Other',
  };
}

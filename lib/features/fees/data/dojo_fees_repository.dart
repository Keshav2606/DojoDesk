import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/fee_models.dart';

class DojoFeesRepository {
  const DojoFeesRepository(this._client);

  final SupabaseClient? _client;

  Future<FeeData> loadFeeData() async {
    final client = _requireClient();
    final academyId = await _currentAcademyId(client);

    final students = await _loadStudents(client, academyId);
    final feeTypes = await _loadFeeTypes(client, academyId);
    final invoiceRows = await client
        .from('fee_invoices')
        .select(
          'id,student_id,fee_type_id,invoice_no,billing_month,amount,due_date,status',
        )
        .eq('academy_id', academyId)
        .neq('status', 'cancelled')
        .order('due_date', ascending: true);
    final paymentRows = await client
        .from('fee_payments')
        .select(
          'id,invoice_id,student_id,amount,payment_mode,payment_date,transaction_ref,receipt_no',
        )
        .eq('academy_id', academyId)
        .order('payment_date', ascending: false)
        .order('created_at', ascending: false);

    final studentNames = {
      for (final student in students) student.id: student.name,
    };
    final paidByInvoice = <String, double>{};
    for (final row in paymentRows) {
      final invoiceId = row['invoice_id'] as String?;
      if (invoiceId == null) continue;
      paidByInvoice[invoiceId] =
          (paidByInvoice[invoiceId] ?? 0) + _toDouble(row['amount']);
    }

    final dueInvoices = <DueFeeInvoice>[];
    for (final row in invoiceRows) {
      final id = row['id'] as String;
      final amount = _toDouble(row['amount']);
      final paidAmount = paidByInvoice[id] ?? 0;
      final dueAmount = (amount - paidAmount).clamp(0, double.infinity);
      final status = row['status'] as String;
      if (status == 'paid' || dueAmount <= 0) continue;

      dueInvoices.add(
        DueFeeInvoice(
          id: id,
          studentId: row['student_id'] as String,
          studentName:
              studentNames[row['student_id'] as String] ?? 'Unknown student',
          feeTypeName: feeTypes[row['fee_type_id'] as String?] ?? 'Fee',
          invoiceNo: row['invoice_no'] as String,
          amount: amount,
          paidAmount: paidAmount,
          dueAmount: dueAmount.toDouble(),
          status: status,
          dueDate: _dateFromDatabase(row['due_date'] as String?),
          billingMonth: _dateFromDatabase(row['billing_month'] as String?),
        ),
      );
    }

    final payments = [
      for (final row in paymentRows)
        FeePaymentRecord(
          id: row['id'] as String,
          studentId: row['student_id'] as String,
          studentName:
              studentNames[row['student_id'] as String] ?? 'Unknown student',
          kind:
              _invoiceFeeName(
                row['invoice_id'] as String?,
                invoiceRows,
                feeTypes,
              ) ??
              'Direct payment',
          amount: _toDouble(row['amount']),
          paymentMode: row['payment_mode'] as String,
          paymentDate:
              _dateFromDatabase(row['payment_date'] as String?) ??
              DateTime.now(),
          receiptNo: row['receipt_no'] as String,
          transactionRef: row['transaction_ref'] as String?,
        ),
    ];

    return FeeData(
      summary: _summaryFrom(dueInvoices, payments),
      dueInvoices: dueInvoices,
      payments: payments,
      students: students,
    );
  }

  Future<void> collectFee(CollectFeeInput input) async {
    if (input.amount <= 0) {
      throw const FormatException('Payment amount must be greater than zero.');
    }

    final client = _requireClient();
    final academyId = await _currentAcademyId(client);
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Please sign in before collecting fees.');
    }

    await client.from('fee_payments').insert({
      'academy_id': academyId,
      'invoice_id': input.invoiceId,
      'student_id': input.studentId,
      'amount': input.amount,
      'payment_mode': input.paymentMode,
      'payment_date': _databaseDate(DateTime.now()),
      'transaction_ref': _blankToNull(input.transactionRef),
      'received_by': userId,
      'receipt_no': _receiptNo(),
      'remarks': _blankToNull(input.remarks),
    });

    final invoiceId = input.invoiceId;
    if (invoiceId != null) {
      await _syncInvoiceStatus(client, academyId, invoiceId);
    }
  }

  Future<List<FeeStudentOption>> _loadStudents(
    SupabaseClient client,
    String academyId,
  ) async {
    final rows = await client
        .from('students')
        .select('id,full_name')
        .eq('academy_id', academyId)
        .eq('status', 'active')
        .order('full_name');
    return [
      for (final row in rows)
        FeeStudentOption(
          id: row['id'] as String,
          name: row['full_name'] as String,
        ),
    ];
  }

  Future<Map<String, String>> _loadFeeTypes(
    SupabaseClient client,
    String academyId,
  ) async {
    final rows = await client
        .from('fee_types')
        .select('id,name')
        .eq('academy_id', academyId)
        .eq('is_active', true);
    return {for (final row in rows) row['id'] as String: row['name'] as String};
  }

  Future<void> _syncInvoiceStatus(
    SupabaseClient client,
    String academyId,
    String invoiceId,
  ) async {
    final invoice = await client
        .from('fee_invoices')
        .select('amount')
        .eq('academy_id', academyId)
        .eq('id', invoiceId)
        .single();
    final paymentRows = await client
        .from('fee_payments')
        .select('amount')
        .eq('academy_id', academyId)
        .eq('invoice_id', invoiceId);
    final paidAmount = paymentRows.fold<double>(
      0,
      (total, row) => total + _toDouble(row['amount']),
    );
    final invoiceAmount = _toDouble(invoice['amount']);
    final status = paidAmount >= invoiceAmount ? 'paid' : 'partial';

    await client
        .from('fee_invoices')
        .update({'status': status})
        .eq('academy_id', academyId)
        .eq('id', invoiceId);
  }

  FeeSummary _summaryFrom(
    List<DueFeeInvoice> dueInvoices,
    List<FeePaymentRecord> payments,
  ) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    final monthlyPayments = payments.where(
      (payment) =>
          !payment.paymentDate.isBefore(monthStart) &&
          payment.paymentDate.isBefore(nextMonth),
    );

    return FeeSummary(
      collectedThisMonth: monthlyPayments.fold<double>(
        0,
        (total, payment) => total + payment.amount,
      ),
      pendingDues: dueInvoices.fold<double>(
        0,
        (total, invoice) => total + invoice.dueAmount,
      ),
      overdueAmount: dueInvoices
          .where((invoice) => invoice.isOverdue)
          .fold<double>(0, (total, invoice) => total + invoice.dueAmount),
      paidStudents: monthlyPayments
          .map((payment) => payment.studentId)
          .toSet()
          .length,
      dueStudents: dueInvoices
          .map((invoice) => invoice.studentId)
          .toSet()
          .length,
    );
  }

  String? _invoiceFeeName(
    String? invoiceId,
    List<dynamic> invoiceRows,
    Map<String, String> feeTypes,
  ) {
    if (invoiceId == null) return null;
    for (final row in invoiceRows) {
      if (row['id'] != invoiceId) continue;
      return feeTypes[row['fee_type_id'] as String?] ?? 'Fee';
    }
    return null;
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw const AuthException(
        'Supabase is not configured. Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY with --dart-define.',
      );
    }
    return client;
  }

  Future<String> _currentAcademyId(SupabaseClient client) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Please sign in before managing fees.');
    }

    final membership = await client
        .from('academy_users')
        .select('academy_id')
        .eq('user_id', userId)
        .eq('is_active', true)
        .limit(1)
        .maybeSingle();

    final academyId = membership?['academy_id'] as String?;
    if (academyId == null) {
      throw const AuthException('No active academy membership found.');
    }

    return academyId;
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  DateTime? _dateFromDatabase(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  String _databaseDate(DateTime date) {
    final localDate = DateTime(date.year, date.month, date.day);
    final year = localDate.year.toString().padLeft(4, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final day = localDate.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _receiptNo() {
    final now = DateTime.now();
    final date = _databaseDate(now).replaceAll('-', '');
    final suffix = now.microsecondsSinceEpoch.remainder(1000000);
    return 'DD-RCPT-$date-$suffix';
  }

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

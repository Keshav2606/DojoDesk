class FeeData {
  const FeeData({
    required this.summary,
    required this.dueInvoices,
    required this.payments,
    required this.students,
  });

  final FeeSummary summary;
  final List<DueFeeInvoice> dueInvoices;
  final List<FeePaymentRecord> payments;
  final List<FeeStudentOption> students;
}

class FeeSummary {
  const FeeSummary({
    required this.collectedThisMonth,
    required this.pendingDues,
    required this.overdueAmount,
    required this.paidStudents,
    required this.dueStudents,
  });

  final double collectedThisMonth;
  final double pendingDues;
  final double overdueAmount;
  final int paidStudents;
  final int dueStudents;
}

class DueFeeInvoice {
  const DueFeeInvoice({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.feeTypeName,
    required this.invoiceNo,
    required this.amount,
    required this.paidAmount,
    required this.dueAmount,
    required this.status,
    this.dueDate,
    this.billingMonth,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String feeTypeName;
  final String invoiceNo;
  final double amount;
  final double paidAmount;
  final double dueAmount;
  final String status;
  final DateTime? dueDate;
  final DateTime? billingMonth;

  bool get isOverdue {
    final date = dueDate;
    if (date == null || dueAmount <= 0) return false;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    return date.isBefore(todayOnly);
  }
}

class FeePaymentRecord {
  const FeePaymentRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.kind,
    required this.amount,
    required this.paymentMode,
    required this.paymentDate,
    required this.receiptNo,
    this.transactionRef,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String kind;
  final double amount;
  final String paymentMode;
  final DateTime paymentDate;
  final String receiptNo;
  final String? transactionRef;
}

class FeeStudentOption {
  const FeeStudentOption({required this.id, required this.name});

  final String id;
  final String name;
}

class CollectFeeInput {
  const CollectFeeInput({
    required this.studentId,
    required this.amount,
    required this.paymentMode,
    this.invoiceId,
    this.transactionRef,
    this.remarks,
  });

  final String studentId;
  final double amount;
  final String paymentMode;
  final String? invoiceId;
  final String? transactionRef;
  final String? remarks;
}

import 'package:flutter/material.dart';

enum FeeStatus { paid, due, overdue, partial }

enum AttendanceState { present, absent, late, excused }

class StatMetric {
  const StatMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    this.note,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final String? note;
}

class QuickAction {
  const QuickAction({
    required this.label,
    required this.icon,
    required this.accent,
  });

  final String label;
  final IconData icon;
  final Color accent;
}

class Student {
  const Student({
    required this.name,
    required this.initials,
    required this.belt,
    required this.batch,
    required this.status,
    required this.feeStatus,
    required this.attendancePercent,
    required this.guardian,
    required this.phone,
  });

  final String name;
  final String initials;
  final String belt;
  final String batch;
  final String status;
  final FeeStatus feeStatus;
  final int attendancePercent;
  final String guardian;
  final String phone;
}

class DojoBatch {
  const DojoBatch({
    required this.name,
    required this.time,
    required this.days,
    required this.assignedLead,
    required this.studentCount,
    required this.focus,
  });

  final String name;
  final String time;
  final String days;
  final String assignedLead;
  final int studentCount;
  final String focus;
}

class FeeDue {
  const FeeDue({
    required this.student,
    required this.feeType,
    required this.amount,
    required this.status,
    required this.month,
  });

  final String student;
  final String feeType;
  final int amount;
  final FeeStatus status;
  final String month;
}

class BeltExam {
  const BeltExam({
    required this.title,
    required this.date,
    required this.batch,
    required this.students,
    required this.targetBelt,
  });

  final String title;
  final String date;
  final String batch;
  final int students;
  final String targetBelt;
}

import 'package:flutter/material.dart';

class TrainingData {
  const TrainingData({
    required this.batches,
    required this.students,
    required this.analytics,
  });

  final List<TrainingBatch> batches;
  final List<TrainingStudent> students;
  final DojoHomeAnalytics analytics;
}

class DojoHomeAnalytics {
  const DojoHomeAnalytics({
    required this.totalStudents,
    required this.activeStudents,
    required this.todayAttendance,
    required this.feesDue,
  });

  final int totalStudents;
  final int activeStudents;
  final int todayAttendance;
  final int feesDue;
}

class TrainingBatch {
  const TrainingBatch({
    required this.id,
    required this.name,
    required this.days,
    required this.startTime,
    required this.endTime,
    required this.studentCount,
    this.description,
  });

  final String id;
  final String name;
  final List<int> days;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int studentCount;
  final String? description;

  String get daysLabel => formatBatchDays(days);
  String get timeLabel =>
      '${formatTimeOfDay(startTime)} - ${formatTimeOfDay(endTime)}';

  int get durationMinutes {
    final start = startTime.hour * 60 + startTime.minute;
    final end = endTime.hour * 60 + endTime.minute;
    return end >= start ? end - start : (24 * 60 - start) + end;
  }
}

class TrainingStudent {
  const TrainingStudent({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.currentBelt,
    required this.status,
    this.batchId,
    required this.batchName,
    this.guardianPhone,
  });

  final String id;
  final String studentCode;
  final String fullName;
  final String currentBelt;
  final String status;
  final String? batchId;
  final String batchName;
  final String? guardianPhone;
}

class CreateBatchInput {
  const CreateBatchInput({
    required this.name,
    required this.dayIndexes,
    required this.startTime,
    required this.durationMinutes,
    this.description,
  });

  final String name;
  final List<int> dayIndexes;
  final TimeOfDay startTime;
  final int durationMinutes;
  final String? description;

  TimeOfDay get endTime {
    final totalMinutes =
        (startTime.hour * 60 + startTime.minute + durationMinutes) % (24 * 60);
    return TimeOfDay(hour: totalMinutes ~/ 60, minute: totalMinutes % 60);
  }
}

class CreateStudentInput {
  const CreateStudentInput({
    required this.fullName,
    required this.batchId,
    required this.currentBelt,
    this.studentCode,
    this.guardianPhone,
  });

  final String fullName;
  final String batchId;
  final String currentBelt;
  final String? studentCode;
  final String? guardianPhone;
}

class AttendanceStudentMark {
  const AttendanceStudentMark({required this.studentId, required this.status});

  final String studentId;
  final String status;
}

class SaveAttendanceInput {
  const SaveAttendanceInput({
    required this.batchId,
    required this.sessionDate,
    required this.marks,
  });

  final String batchId;
  final DateTime sessionDate;
  final List<AttendanceStudentMark> marks;
}

class BatchDay {
  const BatchDay(this.index, this.shortLabel, this.longLabel);

  final int index;
  final String shortLabel;
  final String longLabel;
}

const batchDays = <BatchDay>[
  BatchDay(1, 'M', 'Monday'),
  BatchDay(2, 'T', 'Tuesday'),
  BatchDay(3, 'W', 'Wednesday'),
  BatchDay(4, 'T', 'Thursday'),
  BatchDay(5, 'F', 'Friday'),
  BatchDay(6, 'S', 'Saturday'),
  BatchDay(0, 'S', 'Sunday'),
];

const beltLevels = <String>[
  'white',
  'yellow',
  'orange',
  'green',
  'blue',
  'brown',
  'black',
];

const mwfDays = <int>[1, 3, 5];
const ttsDays = <int>[2, 4, 6];

String formatBatchDays(List<int> days) {
  final ordered = List<int>.from(days)
    ..sort((a, b) => _daySortValue(a).compareTo(_daySortValue(b)));
  if (_sameDays(ordered, mwfDays)) return 'MWF';
  if (_sameDays(ordered, ttsDays)) return 'TTS';
  return ordered
      .map(
        (day) => batchDays.firstWhere((item) => item.index == day).shortLabel,
      )
      .join('');
}

String formatTimeOfDay(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

String timeOfDayToDatabase(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute:00';
}

TimeOfDay timeOfDayFromDatabase(String value) {
  final parts = value.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String displayBelt(String belt) {
  if (belt.isEmpty) return belt;
  return '${belt[0].toUpperCase()}${belt.substring(1)}';
}

bool _sameDays(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  final sortedB = List<int>.from(
    b,
  )..sort((left, right) => _daySortValue(left).compareTo(_daySortValue(right)));
  for (var index = 0; index < a.length; index += 1) {
    if (a[index] != sortedB[index]) return false;
  }
  return true;
}

int _daySortValue(int day) => day == 0 ? 7 : day;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/training_models.dart';

class DojoTrainingRepository {
  const DojoTrainingRepository(this._client);

  final SupabaseClient? _client;

  Future<TrainingData> loadTrainingData() async {
    final client = _requireClient();
    final academyId = await _currentAcademyId(client);
    final batches = await _loadBatches(client, academyId);
    final students = await _loadStudents(client, academyId, batches);
    final analytics = await _loadAnalytics(client, academyId, students);

    return TrainingData(
      batches: batches,
      students: students,
      analytics: analytics,
    );
  }

  Future<void> createBatch(CreateBatchInput input) async {
    final client = _requireClient();
    final academyId = await _currentAcademyId(client);

    final batchRow = await client
        .from('batches')
        .insert({
          'academy_id': academyId,
          'name': input.name.trim(),
          'description': _blankToNull(input.description),
          'is_active': true,
        })
        .select('id')
        .single();

    final batchId = batchRow['id'] as String;
    final schedules = input.dayIndexes
        .map(
          (day) => {
            'batch_id': batchId,
            'day_of_week': day,
            'start_time': timeOfDayToDatabase(input.startTime),
            'end_time': timeOfDayToDatabase(input.endTime),
          },
        )
        .toList();

    if (schedules.isNotEmpty) {
      await client.from('batch_schedules').insert(schedules);
    }
  }

  Future<void> createStudent(CreateStudentInput input) async {
    final client = _requireClient();
    final academyId = await _currentAcademyId(client);
    final studentCode = _studentCode(input);

    final studentRow = await client
        .from('students')
        .insert({
          'academy_id': academyId,
          'student_code': studentCode,
          'full_name': input.fullName.trim(),
          'guardian_phone': _blankToNull(input.guardianPhone),
          'current_belt': input.currentBelt,
          'status': 'active',
        })
        .select('id')
        .single();

    await client.from('student_batches').insert({
      'academy_id': academyId,
      'student_id': studentRow['id'] as String,
      'batch_id': input.batchId,
      'is_active': true,
    });
  }

  Future<void> saveAttendance(SaveAttendanceInput input) async {
    if (input.marks.isEmpty) {
      throw const FormatException('Select at least one student.');
    }

    final client = _requireClient();
    final academyId = await _currentAcademyId(client);
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Please sign in before saving attendance.');
    }

    final sessionDate = _databaseDate(input.sessionDate);
    final sessionRow = await client
        .from('attendance_sessions')
        .upsert({
          'academy_id': academyId,
          'batch_id': input.batchId,
          'session_date': sessionDate,
          'marked_by': userId,
        }, onConflict: 'batch_id,session_date')
        .select('id')
        .single();

    final sessionId = sessionRow['id'] as String;
    final records = input.marks
        .map(
          (mark) => {
            'academy_id': academyId,
            'session_id': sessionId,
            'student_id': mark.studentId,
            'status': mark.status,
          },
        )
        .toList();

    await client
        .from('attendance_records')
        .upsert(records, onConflict: 'session_id,student_id');
  }

  Future<Map<String, String>> loadAttendanceMarks({
    required String batchId,
    required DateTime sessionDate,
  }) async {
    final client = _requireClient();
    final academyId = await _currentAcademyId(client);
    final sessionRow = await client
        .from('attendance_sessions')
        .select('id')
        .eq('academy_id', academyId)
        .eq('batch_id', batchId)
        .eq('session_date', _databaseDate(sessionDate))
        .maybeSingle();

    final sessionId = sessionRow?['id'] as String?;
    if (sessionId == null) return const {};

    final recordRows = await client
        .from('attendance_records')
        .select('student_id,status')
        .eq('academy_id', academyId)
        .eq('session_id', sessionId);

    return {
      for (final row in recordRows)
        row['student_id'] as String: row['status'] as String,
    };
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
      throw const AuthException('Please sign in before managing dojo data.');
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

  Future<List<TrainingBatch>> _loadBatches(
    SupabaseClient client,
    String academyId,
  ) async {
    final rows = await client
        .from('batches')
        .select('id,name,description')
        .eq('academy_id', academyId)
        .eq('is_active', true)
        .order('name');

    final batchIds = rows.map((row) => row['id'] as String).toList();

    final schedulesByBatch = <String, List<Map<String, dynamic>>>{};
    final studentCounts = <String, int>{};

    if (batchIds.isNotEmpty) {
      final scheduleRows = await client
          .from('batch_schedules')
          .select('batch_id,day_of_week,start_time,end_time')
          .inFilter('batch_id', batchIds)
          .order('day_of_week');
      for (final row in scheduleRows) {
        final batchId = row['batch_id'] as String;
        schedulesByBatch.putIfAbsent(batchId, () => []).add(row);
      }

      final linkRows = await client
          .from('student_batches')
          .select('batch_id')
          .eq('academy_id', academyId)
          .eq('is_active', true)
          .inFilter('batch_id', batchIds);
      for (final row in linkRows) {
        final batchId = row['batch_id'] as String;
        studentCounts[batchId] = (studentCounts[batchId] ?? 0) + 1;
      }
    }

    return rows.map((row) {
      final id = row['id'] as String;
      final schedules = schedulesByBatch[id] ?? const [];
      final firstSchedule = schedules.firstOrNull;
      return TrainingBatch(
        id: id,
        name: row['name'] as String,
        description: row['description'] as String?,
        days: schedules
            .map((schedule) => schedule['day_of_week'] as int)
            .toSet()
            .toList(),
        startTime: firstSchedule == null
            ? timeOfDayFromDatabase('18:00:00')
            : timeOfDayFromDatabase(firstSchedule['start_time'] as String),
        endTime: firstSchedule == null
            ? timeOfDayFromDatabase('19:00:00')
            : timeOfDayFromDatabase(firstSchedule['end_time'] as String),
        studentCount: studentCounts[id] ?? 0,
      );
    }).toList();
  }

  Future<List<TrainingStudent>> _loadStudents(
    SupabaseClient client,
    String academyId,
    List<TrainingBatch> batches,
  ) async {
    final rows = await client
        .from('students')
        .select('id,student_code,full_name,current_belt,status,guardian_phone')
        .eq('academy_id', academyId)
        .order('full_name');

    final studentIds = rows.map((row) => row['id'] as String).toList();
    final batchById = {for (final batch in batches) batch.id: batch};
    final activeBatchByStudent = <String, String>{};

    if (studentIds.isNotEmpty) {
      final linkRows = await client
          .from('student_batches')
          .select('student_id,batch_id')
          .eq('academy_id', academyId)
          .eq('is_active', true)
          .inFilter('student_id', studentIds);
      for (final row in linkRows) {
        activeBatchByStudent[row['student_id'] as String] =
            row['batch_id'] as String;
      }
    }

    return rows.map((row) {
      final id = row['id'] as String;
      final batchId = activeBatchByStudent[id];
      return TrainingStudent(
        id: id,
        studentCode: row['student_code'] as String,
        fullName: row['full_name'] as String,
        currentBelt: row['current_belt'] as String,
        status: row['status'] as String,
        guardianPhone: row['guardian_phone'] as String?,
        batchId: batchId,
        batchName: batchById[batchId]?.name ?? 'No active batch',
      );
    }).toList();
  }

  Future<DojoHomeAnalytics> _loadAnalytics(
    SupabaseClient client,
    String academyId,
    List<TrainingStudent> students,
  ) async {
    final activeStudents = students
        .where((student) => student.status == 'active')
        .length;
    final todayAttendance = await _todayAttendanceCount(client, academyId);
    final feesDue = await _feesDueStudentCount(client, academyId);

    return DojoHomeAnalytics(
      totalStudents: students.length,
      activeStudents: activeStudents,
      todayAttendance: todayAttendance,
      feesDue: feesDue,
    );
  }

  Future<int> _todayAttendanceCount(
    SupabaseClient client,
    String academyId,
  ) async {
    final sessionRows = await client
        .from('attendance_sessions')
        .select('id')
        .eq('academy_id', academyId)
        .eq('session_date', _databaseDate(DateTime.now()));
    final sessionIds = sessionRows.map((row) => row['id'] as String).toList();
    if (sessionIds.isEmpty) return 0;

    final presentRows = await client
        .from('attendance_records')
        .select('id')
        .eq('academy_id', academyId)
        .eq('status', 'present')
        .inFilter('session_id', sessionIds);
    return presentRows.length;
  }

  Future<int> _feesDueStudentCount(
    SupabaseClient client,
    String academyId,
  ) async {
    final dueRows = await client
        .from('fee_invoices')
        .select('student_id')
        .eq('academy_id', academyId)
        .inFilter('status', ['unpaid', 'partial']);
    return dueRows.map((row) => row['student_id'] as String).toSet().length;
  }

  String _studentCode(CreateStudentInput input) {
    final providedCode = input.studentCode?.trim();
    if (providedCode != null && providedCode.isNotEmpty) return providedCode;

    final initials = input.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final suffix = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    return 'DD-${initials.isEmpty ? 'ST' : initials}-$suffix';
  }

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  String _databaseDate(DateTime date) {
    final localDate = DateTime(date.year, date.month, date.day);
    final year = localDate.year.toString().padLeft(4, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final day = localDate.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

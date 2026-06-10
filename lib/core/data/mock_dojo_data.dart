import 'package:flutter/material.dart';

import '../models/dojo_models.dart';

const dojoStats = <StatMetric>[
  StatMetric(
    label: 'Total Students',
    value: '148',
    icon: Icons.groups_2_outlined,
    accent: Color(0xFF9E1B22),
    note: '12 new this month',
  ),
  StatMetric(
    label: 'Active Students',
    value: '132',
    icon: Icons.person_pin_circle_outlined,
    accent: Color(0xFFD4942A),
    note: '89% active dojo',
  ),
  StatMetric(
    label: 'Today Attendance',
    value: '86%',
    icon: Icons.fact_check_outlined,
    accent: Color(0xFF2F7D51),
    note: 'Morning batch marked',
  ),
  StatMetric(
    label: 'Fees Due',
    value: '₹42k',
    icon: Icons.account_balance_wallet_outlined,
    accent: Color(0xFFB7791F),
    note: '18 pending dues',
  ),
  StatMetric(
    label: 'Collected This Month',
    value: '₹1.82L',
    icon: Icons.receipt_long_outlined,
    accent: Color(0xFF315B91),
    note: 'Up 14% from last month',
  ),
  StatMetric(
    label: 'Belt Exams',
    value: '3',
    icon: Icons.military_tech_outlined,
    accent: Color(0xFF6D4631),
    note: 'Next on 18 Jun',
  ),
  StatMetric(
    label: 'Tournaments',
    value: '2',
    icon: Icons.emoji_events_outlined,
    accent: Color(0xFF7A3E65),
    note: 'District selections',
  ),
];

const quickActions = <QuickAction>[
  QuickAction(
    label: 'Add Student',
    icon: Icons.person_add_alt_1_outlined,
    accent: Color(0xFF9E1B22),
  ),
  QuickAction(
    label: 'Mark Attendance',
    icon: Icons.checklist_rtl_outlined,
    accent: Color(0xFF2F7D51),
  ),
  QuickAction(
    label: 'Collect Fee',
    icon: Icons.payments_outlined,
    accent: Color(0xFFB7791F),
  ),
  QuickAction(
    label: 'Belt Promotion',
    icon: Icons.workspace_premium_outlined,
    accent: Color(0xFF171615),
  ),
  QuickAction(
    label: 'Tournament Entry',
    icon: Icons.emoji_events_outlined,
    accent: Color(0xFFD4942A),
  ),
  QuickAction(
    label: 'Generate Certificate',
    icon: Icons.picture_as_pdf_outlined,
    accent: Color(0xFF315B91),
  ),
];

const mockStudents = <Student>[
  Student(
    name: 'Aarav Sharma',
    initials: 'AS',
    belt: 'Yellow',
    batch: 'Morning Dojo Batch',
    status: 'Active Kohai',
    feeStatus: FeeStatus.paid,
    attendancePercent: 94,
    guardian: 'Meera Sharma',
    phone: '+91 98765 43210',
  ),
  Student(
    name: 'Ishita Rao',
    initials: 'IR',
    belt: 'Green',
    batch: 'Evening Kumite Batch',
    status: 'Senpai',
    feeStatus: FeeStatus.due,
    attendancePercent: 88,
    guardian: 'Nikhil Rao',
    phone: '+91 98222 11223',
  ),
  Student(
    name: 'Kabir Mehta',
    initials: 'KM',
    belt: 'Orange',
    batch: 'Beginner Kyu Batch',
    status: 'Active Kohai',
    feeStatus: FeeStatus.partial,
    attendancePercent: 81,
    guardian: 'Ritu Mehta',
    phone: '+91 99111 22334',
  ),
  Student(
    name: 'Anaya Patil',
    initials: 'AP',
    belt: 'Blue',
    batch: 'Evening Kumite Batch',
    status: 'Senpai',
    feeStatus: FeeStatus.overdue,
    attendancePercent: 76,
    guardian: 'Suresh Patil',
    phone: '+91 97666 88770',
  ),
];

const mockBatches = <DojoBatch>[
  DojoBatch(
    name: 'Morning Dojo Batch',
    time: '6:00 AM - 7:15 AM',
    days: 'Mon, Wed, Fri',
    assignedLead: 'Sensei Rajan',
    studentCount: 34,
    focus: 'Kihon and discipline',
  ),
  DojoBatch(
    name: 'Evening Kumite Batch',
    time: '6:30 PM - 8:00 PM',
    days: 'Tue, Thu, Sat',
    assignedLead: 'Senpai Kavya',
    studentCount: 42,
    focus: 'Kumite performance',
  ),
  DojoBatch(
    name: 'Beginner Kyu Batch',
    time: '5:00 PM - 6:00 PM',
    days: 'Mon, Tue, Thu',
    assignedLead: 'Sensei Rajan',
    studentCount: 28,
    focus: 'White to yellow belt journey',
  ),
];

const mockDues = <FeeDue>[
  FeeDue(
    student: 'Ishita Rao',
    feeType: 'Monthly Dojo Fee',
    amount: 2500,
    status: FeeStatus.due,
    month: 'June',
  ),
  FeeDue(
    student: 'Anaya Patil',
    feeType: 'Belt Exam Fee',
    amount: 1800,
    status: FeeStatus.overdue,
    month: 'May',
  ),
  FeeDue(
    student: 'Kabir Mehta',
    feeType: 'Gi / Uniform Fee',
    amount: 1200,
    status: FeeStatus.partial,
    month: 'June',
  ),
];

const mockExams = <BeltExam>[
  BeltExam(
    title: 'Junior Kyu Promotion',
    date: '18 Jun 2026',
    batch: 'Beginner Kyu Batch',
    students: 24,
    targetBelt: 'Yellow',
  ),
  BeltExam(
    title: 'Intermediate Belt Examination',
    date: '25 Jun 2026',
    batch: 'Evening Kumite Batch',
    students: 18,
    targetBelt: 'Green',
  ),
  BeltExam(
    title: 'Senior Dan Readiness Review',
    date: '04 Jul 2026',
    batch: 'Advanced Senpai Batch',
    students: 6,
    targetBelt: 'Black',
  ),
];

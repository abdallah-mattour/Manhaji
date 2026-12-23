part of '../teacher_quizzes_screen.dart';

String _fallback(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'غير متوفر';
  }
  return value;
}

String _formatDate(String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  if (parsed == null) return 'غير متوفر';
  return '${parsed.year}/${_two(parsed.month)}/${_two(parsed.day)}';
}

String _two(int value) => value.toString().padLeft(2, '0');

SubjectSummary? _subjectForQuiz(
  List<SubjectSummary> subjects,
  TeacherQuizSummary quiz,
) {
  for (final subject in subjects) {
    if (subject.id == quiz.subjectId) return subject;
  }
  return null;
}

List<ClassStudentSummary> _studentsForGrade(
  List<ClassStudentSummary> students,
  int? gradeLevel,
) {
  if (gradeLevel == null) return students;
  return students.where((student) => student.gradeLevel == gradeLevel).toList();
}

String _assignmentStatusLabel(String status) {
  return switch (status.toUpperCase()) {
    'PUBLISHED' => 'منشور',
    'CLOSED' => 'مغلق',
    _ => status,
  };
}

String _scoreLabel(double? value) {
  if (value == null) return 'غير متوفر';
  return '${value.toStringAsFixed(1)}%';
}

String _questionTypeLabel(String type) {
  return switch (type) {
    'MCQ' => 'اختيار من متعدد',
    'TRUE_FALSE' => 'صح أو خطأ',
    'SHORT_ANSWER' => 'إجابة قصيرة',
    'FILL_BLANK' => 'إكمال فراغ',
    'ORDERING' => 'ترتيب',
    'PRONUNCIATION' => 'نطق',
    'TRACING' => 'تتبع',
    _ => type,
  };
}

String _gradeLabel(int gradeLevel) {
  const labels = {
    1: 'الصف الأول',
    2: 'الصف الثاني',
    3: 'الصف الثالث',
    4: 'الصف الرابع',
    5: 'الصف الخامس',
    6: 'الصف السادس',
    7: 'الصف السابع',
    8: 'الصف الثامن',
    9: 'الصف التاسع',
    10: 'الصف العاشر',
    11: 'الصف الحادي عشر',
    12: 'الصف الثاني عشر',
  };
  return labels[gradeLevel] ?? 'الصف $gradeLevel';
}

extension on String {
  bool get isNotBlank => trim().isNotEmpty;
}

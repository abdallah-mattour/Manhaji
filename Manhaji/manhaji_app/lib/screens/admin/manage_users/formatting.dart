part of '../manage_users_screen.dart';

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    color: AppTheme.cardWhite,
    borderRadius: BorderRadius.circular(AppTheme.radiusM),
    border: Border.all(color: AppTheme.surfaceMuted, width: 1),
    boxShadow: AppTheme.elevationLow,
  );
}

String _contactLabel(UserSummary user) {
  final email = user.email?.trim();
  if (email != null && email.isNotEmpty) return email;
  final phone = user.phone?.trim();
  if (phone != null && phone.isNotEmpty) return phone;
  return 'غير متوفر';
}

String _detailLabel(UserSummary user, {int? childrenCount}) {
  return switch (user.role) {
    'STUDENT' =>
      user.gradeLevel == null
          ? 'الصف غير متوفر'
          : _gradeLabel(user.gradeLevel!),
    'TEACHER' =>
      user.assignedGrade == null
          ? (user.department?.trim().isNotEmpty == true
                ? user.department!.trim()
                : 'المواد من إدارة المواد')
          : 'الصف المخصص: ${_gradeLabel(user.assignedGrade!)}',
    'PARENT' =>
      childrenCount == null
          ? 'ولي أمر'
          : childrenCount == 0
              ? 'لا يوجد أبناء مرتبطون'
              : 'الأبناء المرتبطون: $childrenCount',
    _ => 'غير متوفر',
  };
}

String _gradeLabel(int grade) => grade <= 0 ? 'صف غير محدد' : 'الصف $grade';

Color _roleColor(String role) {
  return switch (role) {
    'STUDENT' => AppTheme.primaryBlue,
    'TEACHER' => AppTheme.primaryGreen,
    'PARENT' => AppTheme.primaryOrange,
    'ADMIN' => AppTheme.primaryPurple,
    _ => AppTheme.textGray,
  };
}

IconData _roleIcon(String role) {
  return switch (role) {
    'STUDENT' => Icons.person_rounded,
    'TEACHER' => Icons.school_rounded,
    'PARENT' => Icons.family_restroom_rounded,
    'ADMIN' => Icons.admin_panel_settings_rounded,
    _ => Icons.person_rounded,
  };
}

String _roleLabel(String role) {
  return switch (role) {
    'STUDENT' => 'طالب',
    'TEACHER' => 'معلم',
    'PARENT' => 'ولي أمر',
    'ADMIN' => 'مشرف',
    _ => role,
  };
}

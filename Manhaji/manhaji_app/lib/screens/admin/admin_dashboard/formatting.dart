part of '../admin_dashboard_screen.dart';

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

String _formatDateTime(String? value) {
  if (value == null || value.trim().isEmpty) return 'غير متوفر';
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  final date =
      '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
  final time =
      '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
  return '$date $time';
}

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

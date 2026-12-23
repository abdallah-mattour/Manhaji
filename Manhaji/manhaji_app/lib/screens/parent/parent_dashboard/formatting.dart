part of '../parent_dashboard_screen.dart';

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppTheme.cardWhite,
    borderRadius: BorderRadius.circular(AppTheme.radiusL),
    boxShadow: AppTheme.elevationLow,
    border: Border.all(color: AppTheme.surfaceSubtle, width: 1),
  );
}

double _lessonProgress(
  int completed,
  int total, {
  required double fallbackPercent,
}) {
  if (total > 0) {
    return (completed / total).clamp(0.0, 1.0).toDouble();
  }
  return (fallbackPercent / 100).clamp(0.0, 1.0).toDouble();
}

String _formatLastActivity(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 'لا يوجد نشاط';
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  final now = DateTime.now();
  final diff = now.difference(parsed);
  if (diff.inDays <= 0) return 'اليوم';
  if (diff.inDays == 1) return 'أمس';
  if (diff.inDays < 7) return 'قبل ${diff.inDays} أيام';
  return '${parsed.year}/${parsed.month.toString().padLeft(2, '0')}/${parsed.day.toString().padLeft(2, '0')}';
}

String _progressStatus(double mastery) {
  if (mastery >= 80) return 'ممتاز';
  if (mastery >= 60) return 'جيد';
  if (mastery > 0) return 'يحتاج دعم';
  return 'بانتظار بيانات';
}

Color _statusColor(double mastery) {
  if (mastery >= 80) return AppTheme.primaryGreen;
  if (mastery >= 60) return AppTheme.primaryBlue;
  if (mastery > 0) return AppTheme.primaryOrange;
  return AppTheme.textGray;
}

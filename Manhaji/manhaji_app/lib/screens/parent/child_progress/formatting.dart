part of '../child_progress_screen.dart';

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppTheme.cardWhite,
    borderRadius: BorderRadius.circular(AppTheme.radiusL),
    boxShadow: AppTheme.elevationLow,
    border: Border.all(color: AppTheme.surfaceSubtle, width: 1),
  );
}

String _initial(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? '؟' : trimmed.substring(0, 1);
}

double _percentProgress(double percent) {
  return (percent / 100).clamp(0.0, 1.0).toDouble();
}

double _lessonProgress(
  int completed,
  int total, {
  required double fallbackPercent,
}) {
  if (total > 0) {
    return (completed / total).clamp(0.0, 1.0).toDouble();
  }
  return _percentProgress(fallbackPercent);
}

String _masteryStatus(double mastery) {
  if (mastery >= 80) return 'ممتاز';
  if (mastery >= 65) return 'جيد';
  if (mastery > 0) return 'يحتاج مراجعة';
  return 'بانتظار بيانات';
}

Color _masteryColor(double mastery) {
  if (mastery >= 80) return AppTheme.primaryGreen;
  if (mastery >= 65) return AppTheme.primaryBlue;
  if (mastery > 0) return AppTheme.primaryOrange;
  return AppTheme.textGray;
}

String _formatDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 'غير متاح';
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  return '${parsed.year}/${parsed.month.toString().padLeft(2, '0')}/${parsed.day.toString().padLeft(2, '0')}';
}

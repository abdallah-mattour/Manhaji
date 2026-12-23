part of '../home_screen.dart';

/// Daily-goal progress card — borrowed composition (warm card, fraction,
/// progress bar, encouraging line) re-created with our tokens + Arabic + RTL.
class _DailyGoalCard extends StatelessWidget {
  final int completed;
  final int total;

  const _DailyGoalCard({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0
        ? 0.0
        : (completed / total).clamp(0.0, 1.0).toDouble();
    final allDone = fraction >= 1.0;
    final message = total == 0
        ? 'ستبدأ دروسك قريباً!'
        : allDone
        ? 'أحسنت! أكملت كل الدروس 🎉'
        : 'استمرّ، أنت تتقدّم بشكل رائع!';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.space4,
        AppTheme.space2,
        AppTheme.space4,
        AppTheme.space2,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.space4),
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          border: Border.all(color: AppTheme.primaryYellow, width: 2),
          boxShadow: AppTheme.elevationLow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text('🎯', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                const Text(
                  'هدف اليوم',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
                const Spacer(),
                Text(
                  total == 0 ? '—' : '$completed / $total',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryTerracotta,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.space3),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 14,
                backgroundColor: AppTheme.surfaceMuted,
                valueColor: const AlwaysStoppedAnimation(
                  AppTheme.primaryYellow,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.space2),
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

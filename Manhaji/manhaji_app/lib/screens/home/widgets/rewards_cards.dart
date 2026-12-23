part of '../home_screen.dart';

/// Home-screen entry to the "مكافآتي" page (level, XP, streak, badges).
/// Styled to match [_RewardsEntryCard] (the shop) but with its own accent so
/// the two are visually distinct.
class _MyRewardsEntryCard extends StatelessWidget {
  const _MyRewardsEntryCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Material(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: InkWell(
          key: const ValueKey('student-my-rewards-entry-card'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.space4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              border: Border.all(
                color: AppTheme.primaryOrange.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: AppTheme.elevationLow,
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryOrange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppTheme.primaryOrange,
                    size: 27,
                  ),
                ),
                const SizedBox(width: AppTheme.space3),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مكافآتي',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                      SizedBox(height: AppTheme.space1),
                      Text(
                        'مستواك، أوسمتك، وإنجازاتك',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.space3),
                const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppTheme.textGray,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RewardsEntryCard extends StatelessWidget {
  const _RewardsEntryCard({
    required this.points,
    required this.streak,
    required this.onTap,
  });

  final int points;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Material(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: InkWell(
          key: const ValueKey('student-rewards-entry-card'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.space4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              border: Border.all(
                color: AppTheme.primaryYellow.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: AppTheme.elevationLow,
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryYellow.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: const Icon(
                    Icons.redeem_rounded,
                    color: AppTheme.primaryYellowDeep,
                    size: 27,
                  ),
                ),
                const SizedBox(width: AppTheme.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'متجر المكافآت',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: AppTheme.space1),
                      const Text(
                        'استخدم نجومك لفتح مكافآت شكلية',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textGray,
                        ),
                      ),
                      const SizedBox(height: AppTheme.space2),
                      Wrap(
                        spacing: AppTheme.space2,
                        runSpacing: AppTheme.space2,
                        children: [
                          _MiniRewardStat(
                            icon: Icons.star_rounded,
                            label: '$points نجمة',
                            color: AppTheme.primaryYellowDeep,
                          ),
                          _MiniRewardStat(
                            icon: Icons.local_fire_department_rounded,
                            label: '$streak يوم',
                            color: AppTheme.primaryOrange,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.space3),
                const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppTheme.textGray,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniRewardStat extends StatelessWidget {
  const _MiniRewardStat({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space2,
        vertical: AppTheme.space1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: AppTheme.space1),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

part of '../parent_dashboard_screen.dart';

class _ChildOverviewCard extends StatelessWidget {
  final ChildSummary child;
  final bool hasAttention;
  final VoidCallback onDetails;

  const _ChildOverviewCard({
    required this.child,
    required this.hasAttention,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final progress = _lessonProgress(
      child.lessonsCompleted,
      child.totalLessons,
      fallbackPercent: child.overallMastery,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: AppTheme.elevationMedium,
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.14),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccountAvatar(
                avatarId: child.avatarId,
                fallbackLabel: child.fullName.trim().isEmpty
                    ? 'طفل'
                    : child.fullName,
                size: 64,
                fallbackColor: AppTheme.primaryGreen,
                borderRadius: AppTheme.radiusPill,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.fullName.trim().isEmpty
                          ? 'طفل بدون اسم'
                          : child.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الصف ${child.gradeLevel}',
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
              _StatusBadge(
                label: _progressStatus(child.overallMastery),
                color: _statusColor(child.overallMastery),
              ),
            ],
          ),
          if (hasAttention) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryOrange.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.priority_high_rounded,
                    color: AppTheme.primaryOrangeDeep,
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'يحتاج بعض المتابعة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryOrangeDeep,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _InlineMetric(
                  icon: Icons.local_fire_department_rounded,
                  label: 'السلسلة',
                  value: '${child.currentStreak} أيام',
                  color: AppTheme.primaryOrange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InlineMetric(
                  icon: Icons.star_rounded,
                  label: 'النقاط',
                  value: '${child.totalPoints}',
                  color: AppTheme.primaryYellowDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _InlineMetric(
                  icon: Icons.check_circle_rounded,
                  label: 'الدروس',
                  value: '${child.lessonsCompleted}/${child.totalLessons}',
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InlineMetric(
                  icon: Icons.history_rounded,
                  label: 'آخر نشاط',
                  value: _formatLastActivity(child.lastLoginAt),
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: AppTheme.primaryGreen.withValues(
                      alpha: 0.10,
                    ),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primaryGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onDetails,
              icon: const Icon(Icons.insights_rounded, size: 20),
              label: const Text('عرض التفاصيل'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

part of '../admin_dashboard_screen.dart';

class _RoleDistributionPanel extends StatelessWidget {
  const _RoleDistributionPanel({required this.stats, required this.totalUsers});

  final AdminStats stats;
  final int totalUsers;

  @override
  Widget build(BuildContext context) {
    final rows = [
      _RoleDistributionRowData(
        label: 'الطلاب',
        value: stats.totalStudents,
        color: AppTheme.primaryBlue,
      ),
      _RoleDistributionRowData(
        label: 'المعلمون',
        value: stats.totalTeachers,
        color: AppTheme.primaryGreen,
      ),
      _RoleDistributionRowData(
        label: 'أولياء الأمور',
        value: stats.totalParents,
        color: AppTheme.primaryOrange,
      ),
      _RoleDistributionRowData(
        label: 'المشرفون',
        value: stats.totalAdmins,
        color: AppTheme.primaryPurple,
      ),
    ];

    return _Panel(
      title: 'توزيع المستخدمين حسب الدور',
      subtitle: 'مشتق من إحصاءات لوحة التحكم.',
      child: Column(
        children: [
          for (final row in rows)
            _RoleDistributionRow(
              data: row,
              ratio: totalUsers == 0 ? 0 : row.value / totalUsers,
            ),
        ],
      ),
    );
  }
}

class _RoleDistributionRowData {
  const _RoleDistributionRowData({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;
}

class _RoleDistributionRow extends StatelessWidget {
  const _RoleDistributionRow({required this.data, required this.ratio});

  final _RoleDistributionRowData data;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space3),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.label,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textGray,
                  ),
                ),
              ),
              Text(
                '${data.value}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.space2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0).toDouble(),
              minHeight: 8,
              backgroundColor: data.color.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(data.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountStatusPanel extends StatelessWidget {
  const _AccountStatusPanel({
    required this.totalUsers,
    required this.activeUsers,
    required this.inactiveUsers,
  });

  final int totalUsers;
  final int? activeUsers;
  final int? inactiveUsers;

  @override
  Widget build(BuildContext context) {
    // Real ratio only: active count over the loaded users list — both come
    // from the same provider list, so the proportion is never fabricated.
    final loadedUsers = activeUsers == null || inactiveUsers == null
        ? null
        : activeUsers! + inactiveUsers!;
    final activeRatio = loadedUsers == null || loadedUsers == 0
        ? null
        : (activeUsers! / loadedUsers).clamp(0.0, 1.0);

    return _Panel(
      title: 'حالة الحسابات',
      subtitle: 'الحسابات النشطة مشتقة من قائمة المستخدمين المحملة.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (activeRatio != null) ...[
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'نسبة الحسابات النشطة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textGray,
                    ),
                  ),
                ),
                Text(
                  '${(activeRatio * 100).round()}%',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.space2),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              child: LinearProgressIndicator(
                value: activeRatio.toDouble(),
                minHeight: 8,
                backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.12),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryGreen,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.space4),
          ],
          _InsightRow(
            icon: Icons.groups_rounded,
            label: 'إجمالي المستخدمين',
            value: '$totalUsers',
            color: AppTheme.primaryBlue,
          ),
          _InsightRow(
            icon: Icons.check_circle_rounded,
            label: 'نشط',
            value: activeUsers == null ? 'غير متوفر' : '$activeUsers',
            color: AppTheme.primaryGreen,
          ),
          _InsightRow(
            icon: Icons.block_rounded,
            label: 'موقوف',
            value: inactiveUsers == null ? 'غير متوفر' : '$inactiveUsers',
            color: AppTheme.primaryRed,
          ),
        ],
      ),
    );
  }
}

class _ContentSnapshotPanel extends StatelessWidget {
  const _ContentSnapshotPanel({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'ملخص المحتوى والتفاعل',
      subtitle: 'حقول إحصائية متاحة من الخادم حالياً.',
      child: Column(
        children: [
          _InsightRow(
            icon: Icons.menu_book_rounded,
            label: 'المواد',
            value: '${stats.totalSubjects}',
            color: AppTheme.primaryBlueDeep,
          ),
          _InsightRow(
            icon: Icons.library_books_rounded,
            label: 'الدروس',
            value: '${stats.totalLessons}',
            color: AppTheme.primaryGreenDeep,
          ),
          _InsightRow(
            icon: Icons.assignment_turned_in_rounded,
            label: 'محاولات الاختبار',
            value: '${stats.totalAttempts}',
            color: AppTheme.primaryYellowDeep,
          ),
          _InsightRow(
            icon: Icons.check_circle_rounded,
            label: 'دروس مكتملة',
            value: '${stats.totalCompletedLessons}',
            color: AppTheme.primaryTerracotta,
          ),
          _InsightRow(
            icon: Icons.trending_up_rounded,
            label: 'طلاب نشطون هذا الأسبوع',
            value: '${stats.activeStudentsThisWeek}',
            color: AppTheme.primaryPurple,
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.space3),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: AppTheme.space3),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.textGray,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.space3),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

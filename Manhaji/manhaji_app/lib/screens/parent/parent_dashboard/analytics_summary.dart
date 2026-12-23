part of '../parent_dashboard_screen.dart';

class _AnalyticsSummaryGrid extends StatelessWidget {
  final _AnalyticsSummary summary;

  const _AnalyticsSummaryGrid({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.family_restroom_rounded,
                title: 'عدد الأطفال',
                value: '${summary.childCount}',
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.wifi_tethering_rounded,
                title: 'أطفال نشطون هذا الأسبوع',
                value: '${summary.activeChildren}',
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.tips_and_updates_rounded,
                title: 'يحتاجون متابعة',
                value: '${summary.attentionCount}',
                color: AppTheme.primaryOrange,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.school_rounded,
                title: 'متوسط الإتقان',
                value: summary.hasChildren
                    ? '${summary.averageMastery.toStringAsFixed(0)}%'
                    : 'بلا بيانات بعد',
                color: AppTheme.primaryPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.fact_check_rounded,
                title: 'اختبارات مصححة حديثاً',
                value: '${summary.recentGradedAttemptsCount}',
                color: AppTheme.primaryGreenDeep,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.event_available_rounded,
                title: 'آخر نشاط مسجل',
                value: summary.latestActivityLabel,
                color: AppTheme.primaryBlueDeep,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 118),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.elevationLow,
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 25),
          // FittedBox keeps long textual values (dates, "بلا بيانات بعد")
          // readable on ~360px-wide devices instead of clipping them.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
          ),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textGray,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsSummary {
  final bool hasChildren;
  final int childCount;
  final int activeChildren;
  final int attentionCount;
  final double averageMastery;
  final int recentGradedAttemptsCount;
  final String latestActivityLabel;

  const _AnalyticsSummary({
    required this.hasChildren,
    required this.childCount,
    required this.activeChildren,
    required this.attentionCount,
    required this.averageMastery,
    required this.recentGradedAttemptsCount,
    required this.latestActivityLabel,
  });

  factory _AnalyticsSummary.fromDashboard(ParentDashboard dashboard) {
    final children = dashboard.children;
    final recentCount = dashboard.recentActivityAcrossChildren.length;

    if (children.isEmpty) {
      return _AnalyticsSummary(
        hasChildren: false,
        childCount: 0,
        activeChildren: 0,
        attentionCount: 0,
        averageMastery: 0,
        recentGradedAttemptsCount: recentCount,
        latestActivityLabel: 'لا يوجد نشاط مسجل بعد',
      );
    }

    final now = DateTime.now();
    var active = 0;
    DateTime? latest;
    for (final child in children) {
      final parsed = DateTime.tryParse(child.lastLoginAt ?? '');
      if (parsed == null) continue;
      if (latest == null || parsed.isAfter(latest)) latest = parsed;
      if (now.difference(parsed).inDays <= 7) active++;
    }

    final attentionCount = dashboard.alerts
        .where((a) => a.studentId != null)
        .map((a) => a.studentId)
        .toSet()
        .length;

    final averageMastery =
        children.fold<double>(0, (sum, child) => sum + child.overallMastery) /
        children.length;

    return _AnalyticsSummary(
      hasChildren: true,
      childCount: children.length,
      activeChildren: active,
      attentionCount: attentionCount,
      averageMastery: averageMastery,
      recentGradedAttemptsCount: recentCount,
      latestActivityLabel: latest == null
          ? 'لا يوجد نشاط مسجل بعد'
          : _formatLastActivity(latest.toIso8601String()),
    );
  }
}

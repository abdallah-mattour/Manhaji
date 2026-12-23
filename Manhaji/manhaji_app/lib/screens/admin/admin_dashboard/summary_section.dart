part of '../admin_dashboard_screen.dart';

class _DashboardSummaryBand extends StatelessWidget {
  const _DashboardSummaryBand({
    required this.totalUsers,
    required this.activeUsers,
    required this.activeStudentsThisWeek,
  });

  final int totalUsers;
  final int? activeUsers;
  final int activeStudentsThisWeek;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final headline = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'إدارة المنصة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: AppTheme.space2),
              Text(
                'إجمالي المستخدمين: $totalUsers',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textGray,
                  height: 1.45,
                ),
              ),
            ],
          );
          final facts = Wrap(
            spacing: AppTheme.space3,
            runSpacing: AppTheme.space3,
            children: [
              _SummaryPill(
                label: 'الحسابات النشطة',
                value: activeUsers == null ? 'غير متوفر' : '$activeUsers',
                color: AppTheme.primaryGreen,
              ),
              _SummaryPill(
                label: 'طلاب نشطون هذا الأسبوع',
                value: '$activeStudentsThisWeek',
                color: AppTheme.primaryBlue,
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headline,
                const SizedBox(height: AppTheme.space4),
                facts,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: headline),
              const SizedBox(width: AppTheme.space5),
              Flexible(child: facts),
            ],
          );
        },
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppTheme.space4;
        final width = constraints.maxWidth;
        final columns = width >= 1160
            ? 4
            : width >= 860
            ? 3
            : width >= 560
            ? 2
            : 1;
        final itemWidth = (width - (gap * (columns - 1))) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }
}

class _DashboardColumns extends StatelessWidget {
  const _DashboardColumns({required this.primary, required this.insights});

  final Widget primary;
  final List<Widget> insights;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 980) {
          // Narrow: stack the users list first, then the insight cards.
          return Column(
            children: [
              primary,
              for (final panel in insights) ...[
                const SizedBox(height: AppTheme.space4),
                panel,
              ],
            ],
          );
        }

        // Wide (RTL): the users table renders on the right with more
        // breathing room, the insight cards on the left of the content.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 8, child: primary),
            const SizedBox(width: AppTheme.space4),
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  for (var i = 0; i < insights.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppTheme.space4),
                    insights[i],
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 180),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space4,
        vertical: AppTheme.space3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppTheme.space1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.textGray,
            ),
          ),
        ],
      ),
    );
  }
}

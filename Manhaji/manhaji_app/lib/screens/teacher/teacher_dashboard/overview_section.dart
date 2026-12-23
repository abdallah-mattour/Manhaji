part of '../teacher_dashboard_screen.dart';

class _TeacherInsightGrid extends StatelessWidget {
  const _TeacherInsightGrid({
    required this.followUpCount,
    required this.mistakeCount,
    required this.publishedQuizCount,
    required this.onOpenStudents,
    required this.onOpenMistakes,
    required this.onOpenQuizzes,
  });

  final int followUpCount;
  final int mistakeCount;
  final int publishedQuizCount;
  final VoidCallback onOpenStudents;
  final VoidCallback onOpenMistakes;
  final VoidCallback onOpenQuizzes;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _InsightCard(
        key: const ValueKey('teacher-insight-follow-up'),
        title: 'الطلاب الذين يحتاجون متابعة',
        value: '$followUpCount',
        subtitle: followUpCount == 0
            ? 'لا توجد بيانات كافية حاليًا'
            : 'إتقان منخفض أو سلسلة متوقفة',
        icon: Icons.priority_high_rounded,
        color: AppTheme.primaryRed,
        onTap: onOpenStudents,
      ),
      _InsightCard(
        key: const ValueKey('teacher-insight-mistakes'),
        title: 'آخر أخطاء الطلاب',
        value: '$mistakeCount',
        subtitle: mistakeCount == 0
            ? 'لا توجد أخطاء مسجلة'
            : 'من تحليل الأخطاء',
        icon: Icons.psychology_alt_rounded,
        color: AppTheme.primaryOrange,
        onTap: onOpenMistakes,
      ),
      _InsightCard(
        key: const ValueKey('teacher-insight-published-quizzes'),
        title: 'الاختبارات المنشورة',
        value: '$publishedQuizCount',
        subtitle: publishedQuizCount == 0
            ? 'لا توجد اختبارات منشورة'
            : 'جاهزة للطلاب',
        icon: Icons.assignment_turned_in_rounded,
        color: AppTheme.primaryGreen,
        onTap: onOpenQuizzes,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 980
            ? 3
            : width >= 640
            ? 2
            : 1;
        const gap = AppTheme.space4;
        final itemWidth = (width - gap * (columns - 1)) / columns;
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

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.space5),
          decoration: _panelDecoration(),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppTheme.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textGray,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.space3),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeacherActionStrip extends StatelessWidget {
  const _TeacherActionStrip({
    required this.onOpenMistakes,
    required this.onOpenQuizzes,
  });

  final VoidCallback onOpenMistakes;
  final VoidCallback onOpenQuizzes;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final actions = [
          _ActionButton(
            key: const ValueKey('teacher-dashboard-open-mistakes'),
            icon: Icons.analytics_rounded,
            label: 'تحليل الأخطاء',
            onPressed: onOpenMistakes,
          ),
          _ActionButton(
            key: const ValueKey('teacher-dashboard-open-quizzes'),
            icon: Icons.add_task_rounded,
            label: 'إنشاء اختبار',
            onPressed: onOpenQuizzes,
          ),
        ];

        return Container(
          padding: const EdgeInsets.all(AppTheme.space4),
          decoration: _panelDecoration(),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppTheme.space3),
                      actions[i],
                    ],
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: actions[0]),
                    const SizedBox(width: AppTheme.space3),
                    Expanded(child: actions[1]),
                  ],
                ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w900,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryTerracotta,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
      ),
    );
  }
}

class _TeacherHeader extends StatelessWidget {
  const _TeacherHeader({required this.dashboard});

  final TeacherDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final department = dashboard.department?.trim();
    final assignedGrade = dashboard.assignedGrade;
    final meta = [
      if (department != null && department.isNotEmpty) department,
      if (assignedGrade != null) 'الصف $assignedGrade',
    ];

    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.primaryTerracotta.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: AppTheme.primaryTerracotta,
              size: 32,
            ),
          ),
          const SizedBox(width: AppTheme.space4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً، ${dashboard.fullName.trim().isEmpty ? "المعلم" : dashboard.fullName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: AppTheme.space1),
                Text(
                  meta.isEmpty
                      ? 'متابعة صفك من مؤشرات حقيقية'
                      : meta.join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textGray,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.dashboard, required this.onOpenStudents});

  final TeacherDashboard dashboard;
  final VoidCallback onOpenStudents;

  @override
  Widget build(BuildContext context) {
    final cards = [
      StaffMetricCard(
        title: 'إجمالي الطلاب',
        value: '${dashboard.totalStudents}',
        subtitle: 'افتح قائمة الطلاب',
        icon: Icons.people_alt_rounded,
        color: AppTheme.primaryBlue,
        onTap: onOpenStudents,
      ),
      StaffMetricCard(
        title: 'النشطون هذا الأسبوع',
        value: '${dashboard.activeThisWeek}',
        subtitle: 'متابعة نشاط الصف',
        icon: Icons.trending_up_rounded,
        color: AppTheme.primaryGreen,
        onTap: onOpenStudents,
      ),
      StaffMetricCard(
        title: 'الدروس المكتملة',
        value: '${dashboard.lessonsCompletedTotal}',
        subtitle: 'إنجازات الطلاب',
        icon: Icons.check_circle_outline_rounded,
        color: AppTheme.primaryPurple,
        onTap: onOpenStudents,
      ),
      StaffMetricCard(
        title: 'متوسط الإتقان',
        value: '${dashboard.averageMasteryAcrossClass.toStringAsFixed(0)}%',
        subtitle: 'متوسط الصف الحالي',
        icon: Icons.insights_rounded,
        color: AppTheme.primaryOrange,
        onTap: onOpenStudents,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1120
            ? 4
            : width >= 720
            ? 2
            : 1;
        const spacing = AppTheme.space4;
        final cardWidth = (width - (columns - 1) * spacing) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}

part of '../teacher_dashboard_screen.dart';

class _ClassPulseCard extends StatelessWidget {
  const _ClassPulseCard({required this.dashboard});

  final TeacherDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final activeRatio = dashboard.totalStudents > 0
        ? (dashboard.activeThisWeek / dashboard.totalStudents)
              .clamp(0.0, 1.0)
              .toDouble()
        : 0.0;
    final masteryRatio = (dashboard.averageMasteryAcrossClass / 100)
        .clamp(0.0, 1.0)
        .toDouble();

    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(
            title: 'نبض الصف',
            subtitle: 'مؤشرات مختصرة من لوحة المعلم',
          ),
          const SizedBox(height: AppTheme.space5),
          _ProgressRow(
            label: 'النشاط الأسبوعي',
            value: '${(activeRatio * 100).round()}%',
            progress: activeRatio,
            color: AppTheme.primaryGreen,
          ),
          const SizedBox(height: AppTheme.space4),
          _ProgressRow(
            label: 'متوسط الإتقان',
            value: '${dashboard.averageMasteryAcrossClass.toStringAsFixed(0)}%',
            progress: masteryRatio,
            color: AppTheme.primaryOrange,
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  final String label;
  final String value;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.space2),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusS),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.10),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _TopStudentsCard extends StatelessWidget {
  const _TopStudentsCard({required this.students, required this.onOpenAll});

  final List<ClassStudentSummary> students;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            title: 'أفضل الطلاب',
            subtitle: 'ترتيب مختصر حسب بيانات الصف',
            actionLabel: 'عرض الكل',
            onAction: onOpenAll,
          ),
          const SizedBox(height: AppTheme.space4),
          if (students.isEmpty)
            const _EmptyAnalyticsCard(
              icon: Icons.people_outline_rounded,
              title: 'لا يوجد طلاب حالياً',
              message: 'ستظهر قائمة الطلاب بعد ربطهم بحساب المعلم.',
            )
          else
            Column(
              children: [
                for (var i = 0; i < students.length; i++) ...[
                  _StudentRow(student: students[i], rank: i + 1),
                  if (i != students.length - 1)
                    const Divider(height: 1, color: AppTheme.surfaceMuted),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student, required this.rank});

  final ClassStudentSummary student;
  final int rank;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radiusS),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.teacherStudentDetail,
        arguments: StudentDetailArgs(student.studentId),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTheme.space3),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.primaryTerracotta.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppTheme.radiusS),
              ),
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryTerracotta,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.space3),
            CircleAvatar(
              backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
              child: Text(
                student.fullName.isNotEmpty ? student.fullName[0] : '?',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'النقاط: ${student.totalPoints} • الإتقان: ${student.averageMastery.toStringAsFixed(0)}%',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_rounded,
              size: 16,
              color: AppTheme.textLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowUpStudentsCard extends StatelessWidget {
  const _FollowUpStudentsCard({
    required this.students,
    required this.onOpenAll,
  });

  final List<ClassStudentSummary> students;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    final visible = students.take(4).toList(growable: false);
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            title: 'الطلاب الذين يحتاجون متابعة',
            subtitle: 'طلاب بإتقان أقل من 60% أو سلسلة أيام متوقفة',
            actionLabel: 'عرض الطلاب',
            onAction: onOpenAll,
          ),
          const SizedBox(height: AppTheme.space4),
          if (visible.isEmpty)
            const _EmptyAnalyticsCard(
              icon: Icons.verified_rounded,
              title: 'لا توجد بيانات كافية حاليًا',
              message: 'عند توفر طلاب بإتقان منخفض ستظهر أسماؤهم هنا.',
            )
          else
            Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  _FollowUpStudentRow(student: visible[i]),
                  if (i != visible.length - 1)
                    const Divider(height: 1, color: AppTheme.surfaceMuted),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _FollowUpStudentRow extends StatelessWidget {
  const _FollowUpStudentRow({required this.student});

  final ClassStudentSummary student;

  @override
  Widget build(BuildContext context) {
    final reason = student.averageMastery < 60
        ? 'الإتقان ${student.averageMastery.toStringAsFixed(0)}%'
        : 'السلسلة متوقفة';
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radiusS),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.teacherStudentDetail,
        arguments: StudentDetailArgs(student.studentId),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTheme.space3),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryRed.withValues(alpha: 0.10),
              child: Text(
                student.fullName.isNotEmpty ? student.fullName[0] : '?',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryRed,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reason,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_rounded,
              size: 16,
              color: AppTheme.textLight,
            ),
          ],
        ),
      ),
    );
  }
}

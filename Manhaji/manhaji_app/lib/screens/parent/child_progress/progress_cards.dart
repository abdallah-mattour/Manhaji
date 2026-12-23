part of '../child_progress_screen.dart';

class _ProfileSummaryCard extends StatelessWidget {
  final StudentDetail student;

  const _ProfileSummaryCard({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.12),
                child: Text(
                  _initial(student.fullName),
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.fullName.trim().isEmpty
                          ? 'طفل بدون اسم'
                          : student.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الصف ${student.gradeLevel}',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textGray,
                      ),
                    ),
                    if (student.lastLoginAt != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'آخر نشاط: ${_formatDate(student.lastLoginAt)}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textGray,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _StatusBadge(
                label: _masteryStatus(student.overallMastery),
                color: _masteryColor(student.overallMastery),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SmallStat(
                  icon: Icons.star_rounded,
                  label: 'النقاط',
                  value: '${student.totalPoints}',
                  color: AppTheme.primaryYellowDeep,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SmallStat(
                  icon: Icons.local_fire_department_rounded,
                  label: 'السلسلة',
                  value: '${student.currentStreak}',
                  color: AppTheme.primaryOrange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SmallStat(
                  icon: Icons.school_rounded,
                  label: 'الإتقان',
                  value: '${student.overallMastery.toStringAsFixed(0)}%',
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverallProgressCard extends StatelessWidget {
  final StudentDetail student;

  const _OverallProgressCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final progress = _percentProgress(student.overallMastery);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'التقدم العام',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 11,
              backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.10),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _InfoLine(label: 'دروس مكتملة', value: '${student.lessonsCompleted}'),
          _InfoLine(
            label: 'دروس قيد التقدم',
            value: '${student.lessonsInProgress}',
          ),
          _InfoLine(
            label: 'محاولات الاختبار',
            value: '${student.totalAttempts}',
          ),
          _InfoLine(
            label: 'متوسط الاختبارات',
            value: '${student.averageScore.toStringAsFixed(1)}%',
          ),
        ],
      ),
    );
  }
}

class _SubjectProgressCard extends StatelessWidget {
  final SubjectMasterySummary subject;

  const _SubjectProgressCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    final progress = _lessonProgress(
      subject.lessonsCompleted,
      subject.totalLessons,
      fallbackPercent: subject.averageMastery,
    );
    final color = _masteryColor(subject.averageMastery);
    final remaining = (subject.totalLessons - subject.lessonsCompleted).clamp(
      0,
      9999,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  subject.subjectName.trim().isEmpty
                      ? 'مادة بدون اسم'
                      : subject.subjectName,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              _StatusBadge(
                label: _masteryStatus(subject.averageMastery),
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: color.withValues(alpha: 0.10),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${subject.averageMastery.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Phase 6B: remaining-lessons state (previously the standalone
          // "قائمة إنجاز الدروس" section) and strength/review chips
          // (previously "نقاط القوة" / "نقاط تحتاج مراجعة") merged here.
          // Thresholds preserved exactly: strength >= 75, review < 65.
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${subject.lessonsCompleted} / ${subject.totalLessons} درس مكتمل',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textGray,
                ),
              ),
              _StatusBadge(
                label: remaining == 0 ? 'مكتمل' : 'متبقي $remaining',
                color: remaining == 0
                    ? AppTheme.primaryGreen
                    : AppTheme.primaryBlue,
              ),
              if (subject.averageMastery >= 75)
                const _StatusBadge(
                  label: 'نقطة قوة',
                  color: AppTheme.primaryGreen,
                )
              else if (subject.averageMastery < 65)
                const _StatusBadge(
                  label: 'تحتاج مراجعة',
                  color: AppTheme.primaryOrange,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

part of '../teacher_dashboard_screen.dart';

class _PublishedQuizzesCard extends StatelessWidget {
  const _PublishedQuizzesCard({
    required this.quizzes,
    required this.isLoading,
    required this.error,
    required this.onOpenAll,
  });

  final List<TeacherQuizSummary> quizzes;
  final bool isLoading;
  final String? error;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    final visible = quizzes.take(4).toList(growable: false);
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            title: 'الاختبارات المنشورة',
            subtitle: 'اختبارات منشورة من قائمة اختباراتك',
            actionLabel: 'إدارة الاختبارات',
            onAction: onOpenAll,
          ),
          const SizedBox(height: AppTheme.space4),
          if (isLoading)
            const _EmptyAnalyticsCard(
              icon: Icons.hourglass_top_rounded,
              title: 'جاري تحميل الاختبارات',
              message: 'يتم جلب قائمة الاختبارات من الخادم.',
            )
          else if (error != null)
            _EmptyAnalyticsCard(
              icon: Icons.cloud_off_rounded,
              title: 'تعذر تحميل الاختبارات',
              message: error!,
            )
          else if (visible.isEmpty)
            const _EmptyAnalyticsCard(
              icon: Icons.assignment_outlined,
              title: 'لا توجد اختبارات منشورة',
              message: 'أنشئ اختباراً ثم انشره ليظهر هنا.',
            )
          else
            Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  _QuizRow(quiz: visible[i]),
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

class _QuizRow extends StatelessWidget {
  const _QuizRow({required this.quiz});

  final TeacherQuizSummary quiz;

  @override
  Widget build(BuildContext context) {
    final subject = quiz.subjectName?.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.space3),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
            ),
            child: const Icon(
              Icons.assignment_turned_in_rounded,
              color: AppTheme.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quiz.title,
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
                  [
                    if (subject != null && subject.isNotEmpty) subject,
                    '${quiz.questionCount} سؤال',
                  ].join(' • '),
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
        ],
      ),
    );
  }
}

class _RecentMistakesCard extends StatelessWidget {
  const _RecentMistakesCard({
    required this.mistakes,
    required this.isLoading,
    required this.error,
    required this.onOpenAll,
  });

  final List<TeacherMistakeRow> mistakes;
  final bool isLoading;
  final String? error;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    final visible = mistakes.take(5).toList(growable: false);
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            title: 'آخر أخطاء الطلاب',
            subtitle: 'أحدث الأخطاء المتاحة من تحليل الأخطاء',
            actionLabel: 'تحليل الأخطاء',
            onAction: onOpenAll,
          ),
          const SizedBox(height: AppTheme.space4),
          if (isLoading)
            const _EmptyAnalyticsCard(
              icon: Icons.hourglass_top_rounded,
              title: 'جاري تحميل الأخطاء',
              message: 'يتم جلب تحليل الأخطاء من الخادم.',
            )
          else if (error != null)
            _EmptyAnalyticsCard(
              icon: Icons.cloud_off_rounded,
              title: 'تعذر تحميل الأخطاء',
              message: error!,
            )
          else if (visible.isEmpty)
            const _EmptyAnalyticsCard(
              icon: Icons.check_circle_outline_rounded,
              title: 'لا توجد أخطاء مسجلة',
              message: 'ستظهر الأخطاء هنا بعد أن يجيب الطلاب على الأسئلة.',
            )
          else
            Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  _MistakeRow(row: visible[i]),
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

class _MistakeRow extends StatelessWidget {
  const _MistakeRow({required this.row});

  final TeacherMistakeRow row;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.space3),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.primaryOrange.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppTheme.radiusS),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppTheme.primaryOrange,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.space3),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.studentName.trim().isEmpty
                      ? 'طالب غير معروف'
                      : row.studentName,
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
                  row.lessonTitle.trim().isEmpty
                      ? row.subjectName
                      : row.lessonTitle,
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
          const SizedBox(width: AppTheme.space3),
          Expanded(
            flex: 4,
            child: Text(
              row.questionText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textGray,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.space3),
          _MiniBadge(
            label: '${row.mistakeCount} خطأ',
            color: row.commonMistake
                ? AppTheme.primaryRed
                : AppTheme.primaryOrange,
          ),
        ],
      ),
    );
  }
}

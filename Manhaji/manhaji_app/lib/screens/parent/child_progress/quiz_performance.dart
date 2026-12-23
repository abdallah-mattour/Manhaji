part of '../child_progress_screen.dart';

class _QuizPerformanceSummary extends StatelessWidget {
  final StudentDetail student;

  const _QuizPerformanceSummary({required this.student});

  @override
  Widget build(BuildContext context) {
    if (student.totalAttempts == 0) {
      return const _EmptyInfoCard(
        icon: Icons.quiz_rounded,
        title: 'لا توجد اختبارات حديثة بعد',
        message: 'عندما يكمل الطفل اختباراً ستظهر النتيجة والتوصية هنا.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoLine(label: 'عدد المحاولات', value: '${student.totalAttempts}'),
          _InfoLine(
            label: 'متوسط الأداء',
            value: '${student.averageScore.toStringAsFixed(1)}%',
          ),
          if (student.recentAttempts.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'آخر الاختبارات',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < student.recentAttempts.length; i++) ...[
              _AttemptRow(attempt: student.recentAttempts[i]),
              if (i != student.recentAttempts.length - 1)
                const Divider(height: 18),
            ],
          ],
        ],
      ),
    );
  }
}

class _AttemptRow extends StatelessWidget {
  final QuizAttemptSummary attempt;

  const _AttemptRow({required this.attempt});

  @override
  Widget build(BuildContext context) {
    final score = attempt.score;
    final scoreColor = score == null
        ? AppTheme.textGray
        : score >= 80
        ? AppTheme.primaryGreen
        : score >= 60
        ? AppTheme.primaryBlue
        : AppTheme.primaryOrange;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scoreColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.quiz_rounded, color: scoreColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                attempt.quizTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              if (attempt.subjectName != null || attempt.lessonTitle != null)
                Text(
                  [
                    attempt.subjectName,
                    attempt.lessonTitle,
                  ].whereType<String>().join(' — '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textGray,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _StatusBadge(
          label: score != null ? '${score.toStringAsFixed(0)}%' : 'قيد التقدم',
          color: scoreColor,
        ),
      ],
    );
  }
}

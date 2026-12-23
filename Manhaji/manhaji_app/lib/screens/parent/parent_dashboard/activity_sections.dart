part of '../parent_dashboard_screen.dart';

/// Phase 6A: unified follow-up section. Backend-driven alerts only, shown
/// once, sorted by severity (HIGH first) and grouped per child.
class _FollowUpSection extends StatelessWidget {
  final List<ParentAlert> alerts;

  const _FollowUpSection({required this.alerts});

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const _DashboardDataPlaceholder(
        icon: Icons.notifications_none_rounded,
        title: 'لا توجد تنبيهات حالياً',
        message: 'كل الأطفال المرتبطين بحسابك يسيرون بشكل جيد حالياً.',
      );
    }

    final sorted = [...alerts]
      ..sort((a, b) {
        final aHigh = a.severity == 'HIGH' ? 0 : 1;
        final bHigh = b.severity == 'HIGH' ? 0 : 1;
        return aHigh.compareTo(bHigh);
      });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < sorted.length; i++) ...[
            _FollowUpTile(alert: sorted[i]),
            if (i != sorted.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _FollowUpTile extends StatelessWidget {
  final ParentAlert alert;

  const _FollowUpTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final isHigh = alert.severity == 'HIGH';
    final color = isHigh ? AppTheme.primaryRed : AppTheme.primaryOrange;
    final studentName = alert.studentName.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
          ),
          child: Icon(
            isHigh ? Icons.warning_rounded : Icons.info_outline_rounded,
            color: color,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (studentName.isNotEmpty)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusBadge(
                      label: isHigh ? 'عاجل' : 'للمتابعة',
                      color: color,
                    ),
                  ],
                ),
              if (studentName.isNotEmpty) const SizedBox(height: 3),
              Text(
                alert.message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textGray,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentActivitySection extends StatelessWidget {
  final List<QuizAttemptSummary> activities;

  const _RecentActivitySection({required this.activities});

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return const _DashboardDataPlaceholder(
        icon: Icons.quiz_rounded,
        title: 'لا توجد نتائج اختبارات حديثة بعد',
        message: 'عندما يكمل الطفل اختباراً ستظهر هنا النتيجة والمادة.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < activities.length; i++) ...[
            _AttemptTile(activity: activities[i]),
            if (i != activities.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _AttemptTile extends StatelessWidget {
  final QuizAttemptSummary activity;

  const _AttemptTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    final score = activity.score;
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
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scoreColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.quiz_rounded, color: scoreColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.quizTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              if (activity.subjectName != null || activity.lessonTitle != null)
                Text(
                  [
                    activity.subjectName,
                    activity.lessonTitle,
                  ].whereType<String>().join(' — '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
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

class _HomeRecommendations extends StatelessWidget {
  final List<ParentRecommendation> recommendations;

  const _HomeRecommendations({required this.recommendations});

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const _DashboardDataPlaceholder(
        icon: Icons.home_work_rounded,
        title: 'لا توجد اقتراحات حالياً',
        message:
            'أطفالك يسيرون بشكل جيد! ستظهر مؤشرات مساعدة هنا عند الحاجة لمتابعة إضافية.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < recommendations.length; i++) ...[
            _DashboardRecommendationTile(recommendation: recommendations[i]),
            if (i != recommendations.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _DashboardRecommendationTile extends StatelessWidget {
  final ParentRecommendation recommendation;

  const _DashboardRecommendationTile({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final isHigh = recommendation.priority == 'HIGH';
    final color = isHigh ? AppTheme.primaryOrangeDeep : AppTheme.primaryGreen;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.home_work_rounded, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recommendation.title,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                recommendation.message,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textGray,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

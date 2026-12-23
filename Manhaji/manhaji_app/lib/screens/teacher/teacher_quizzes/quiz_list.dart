part of '../teacher_quizzes_screen.dart';

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel({required this.quizCount, required this.onCreate});

  final int quizCount;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: _panelDecoration(),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppTheme.space4,
        runSpacing: AppTheme.space3,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _IconBox(
                icon: Icons.assignment_turned_in_rounded,
                color: AppTheme.primaryTerracotta,
              ),
              const SizedBox(width: AppTheme.space4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'اختباراتك الحالية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: AppTheme.space1),
                  Text(
                    quizCount == 0
                        ? 'ابدأ بإنشاء اختبار من الأسئلة المتاحة لك'
                        : '$quizCount اختبار محفوظ ضمن نطاق موادك',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textGray,
                    ),
                  ),
                ],
              ),
            ],
          ),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
            label: const Text('إنشاء اختبار جديد'),
          ),
        ],
      ),
    );
  }
}

class _QuizGrid extends StatelessWidget {
  const _QuizGrid({required this.quizzes});

  final List<TeacherQuizSummary> quizzes;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1040
            ? 3
            : constraints.maxWidth >= 700
            ? 2
            : 1;
        const spacing = AppTheme.space4;
        final width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final quiz in quizzes)
              SizedBox(
                width: width,
                child: _QuizCard(quiz: quiz),
              ),
          ],
        );
      },
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({required this.quiz});

  final TeacherQuizSummary quiz;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final assignments = provider.quizAssignmentsFor(quiz.id);
    final hasAssignments = assignments?.isNotEmpty ?? false;
    final status = _effectiveStatus(quiz, hasAssignments);
    // Publish only when the backend says this teacher owns the draft; a
    // draft-looking quiz can be a legacy lesson quiz or another teacher's.
    final canPublish = status == _QuizUiStatus.draft && quiz.canPublish;
    final blockedNote = status == _QuizUiStatus.draft && !quiz.canPublish
        ? _publishBlockedMessage(quiz.publishBlockedReason)
        : null;
    // Assignments endpoint also requires ownership — hide it for quizzes
    // this teacher does not own to avoid a guaranteed 403.
    final isForeignQuiz =
        quiz.publishBlockedReason == 'LEGACY_QUIZ' ||
        quiz.publishBlockedReason == 'NOT_OWNER';

    return Container(
      padding: const EdgeInsets.all(AppTheme.space5),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconBox(icon: Icons.quiz_rounded, color: AppTheme.primaryBlue),
              const SizedBox(width: AppTheme.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title.isEmpty ? 'اختبار بدون عنوان' : quiz.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: AppTheme.space1),
                    Text(
                      _fallback(quiz.subjectName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
              const SizedBox(width: AppTheme.space2),
              _StatusChip(status: status),
            ],
          ),
          const SizedBox(height: AppTheme.space4),
          Wrap(
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              _InfoChip(
                icon: Icons.help_outline_rounded,
                label: '${quiz.questionCount} سؤال',
              ),
              if (quiz.lessonTitle != null && quiz.lessonTitle!.isNotBlank)
                _InfoChip(
                  icon: Icons.menu_book_rounded,
                  label: quiz.lessonTitle!,
                ),
            ],
          ),
          const SizedBox(height: AppTheme.space4),
          Text(
            'تاريخ الإنشاء: ${_formatDate(quiz.createdAt)}',
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textLight,
            ),
          ),
          const SizedBox(height: AppTheme.space4),
          if (blockedNote != null) ...[
            Row(
              key: Key('teacher_quiz_blocked_note_${quiz.id}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppTheme.textGray,
                ),
                const SizedBox(width: AppTheme.space2),
                Expanded(
                  child: Text(
                    blockedNote,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textGray,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.space3),
          ],
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              if (canPublish)
                FilledButton.icon(
                  key: Key('teacher_quiz_publish_${quiz.id}'),
                  onPressed: () => _openPublishDialog(context),
                  icon: const Icon(Icons.publish_rounded),
                  label: const Text('نشر / تعيين'),
                ),
              if (!isForeignQuiz)
                OutlinedButton.icon(
                  key: Key('teacher_quiz_assignments_${quiz.id}'),
                  onPressed: () => _openAssignmentsDialog(context),
                  icon: const Icon(Icons.groups_rounded),
                  label: const Text('التعيينات'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _publishBlockedMessage(String? reason) {
    return switch (reason) {
      'LEGACY_QUIZ' => 'هذا اختبار قديم، أنشئ نسخة جديدة لنشره للطلاب',
      _ => 'غير قابل للنشر من هذا الحساب',
    };
  }

  _QuizUiStatus _effectiveStatus(
    TeacherQuizSummary quiz,
    bool hasLoadedAssignments,
  ) {
    if (quiz.isArchived) return _QuizUiStatus.archived;
    if (quiz.isPublished || hasLoadedAssignments) {
      return _QuizUiStatus.published;
    }
    return _QuizUiStatus.draft;
  }

  void _openPublishDialog(BuildContext context) {
    final provider = context.read<TeacherProvider>();
    showDialog<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: _PublishQuizDialog(quiz: quiz),
      ),
    );
  }

  void _openAssignmentsDialog(BuildContext context) {
    final provider = context.read<TeacherProvider>();
    showDialog<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: _QuizAssignmentsDialog(quiz: quiz),
      ),
    );
  }
}

class _EmptyQuizzesPanel extends StatelessWidget {
  const _EmptyQuizzesPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space8),
      decoration: _panelDecoration(),
      child: const Column(
        children: [
          Icon(Icons.inbox_rounded, size: 56, color: AppTheme.textLight),
          SizedBox(height: AppTheme.space4),
          Text(
            'لا توجد اختبارات بعد',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textGray,
            ),
          ),
        ],
      ),
    );
  }
}

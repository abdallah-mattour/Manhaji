part of '../teacher_quizzes_screen.dart';

class _QuizAssignmentsDialog extends StatefulWidget {
  const _QuizAssignmentsDialog({required this.quiz});

  final TeacherQuizSummary quiz;

  @override
  State<_QuizAssignmentsDialog> createState() => _QuizAssignmentsDialogState();
}

class _QuizAssignmentsDialogState extends State<_QuizAssignmentsDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TeacherProvider>().loadQuizAssignments(widget.quiz.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.all(AppTheme.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
          child: Consumer<TeacherProvider>(
            builder: (context, provider, _) {
              final isLoading = provider.isLoadingQuizAssignments(
                widget.quiz.id,
              );
              final error = provider.quizAssignmentsErrorFor(widget.quiz.id);
              final assignments =
                  provider.quizAssignmentsFor(widget.quiz.id) ??
                  const <TeacherQuizAssignment>[];

              return Column(
                children: [
                  _AssignmentsDialogHeader(
                    title: widget.quiz.title,
                    onClose: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.space5),
                      child: _AssignmentsBody(
                        isLoading: isLoading,
                        error: error,
                        assignments: assignments,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AssignmentsDialogHeader extends StatelessWidget {
  const _AssignmentsDialogHeader({required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space5,
        vertical: AppTheme.space4,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.surfaceMuted)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تعيينات الاختبار',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: AppTheme.space1),
                Text(
                  title.isEmpty ? 'اختبار بدون عنوان' : title,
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
          IconButton(
            tooltip: 'إغلاق',
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _AssignmentsBody extends StatelessWidget {
  const _AssignmentsBody({
    required this.isLoading,
    required this.error,
    required this.assignments,
  });

  final bool isLoading;
  final String? error;
  final List<TeacherQuizAssignment> assignments;

  @override
  Widget build(BuildContext context) {
    if (isLoading && assignments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && assignments.isEmpty) {
      return _InlineEmptyState(
        icon: Icons.error_outline_rounded,
        message: error!,
      );
    }
    if (assignments.isEmpty) {
      return const _InlineEmptyState(
        icon: Icons.inbox_rounded,
        message: 'لا توجد تعيينات لهذا الاختبار',
      );
    }
    return ListView.separated(
      itemCount: assignments.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppTheme.space4),
      itemBuilder: (context, index) {
        return _AssignmentCard(assignment: assignments[index]);
      },
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.assignment});

  final TeacherQuizAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherProvider>();
    final results = provider.assignmentResultsFor(assignment.assignmentId);
    final isLoadingResults = provider.isLoadingAssignmentResults(
      assignment.assignmentId,
    );
    final resultsError = provider.assignmentResultsErrorFor(
      assignment.assignmentId,
    );

    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              _InfoChip(
                icon: Icons.group_rounded,
                label: '${assignment.assignedCount} طالب',
              ),
              _InfoChip(
                icon: Icons.publish_rounded,
                label: 'نشر: ${_formatDate(assignment.publishedAt)}',
              ),
              _InfoChip(
                icon: Icons.event_rounded,
                label: 'التسليم: ${_formatDate(assignment.dueAt)}',
              ),
              _InfoChip(
                icon: Icons.repeat_rounded,
                label: 'المحاولات: ${assignment.maxAttempts ?? 1}',
              ),
              _InfoChip(
                icon: Icons.verified_rounded,
                label: _assignmentStatusLabel(assignment.status),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.space3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: isLoadingResults
                  ? null
                  : () => context.read<TeacherProvider>().loadAssignmentResults(
                      assignment.assignmentId,
                    ),
              icon: isLoadingResults
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.analytics_rounded),
              label: const Text('عرض النتائج'),
            ),
          ),
          if (resultsError != null) ...[
            const SizedBox(height: AppTheme.space2),
            Text(
              resultsError,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: AppTheme.error,
              ),
            ),
          ],
          if (results != null) ...[
            const SizedBox(height: AppTheme.space3),
            Wrap(
              spacing: AppTheme.space2,
              runSpacing: AppTheme.space2,
              children: [
                _InfoChip(
                  icon: Icons.groups_rounded,
                  label: 'عدد الطلاب ${results.assignedCount}',
                ),
                _InfoChip(
                  icon: Icons.check_circle_rounded,
                  label: 'المكتملون ${results.completedCount}',
                ),
                _InfoChip(
                  icon: Icons.percent_rounded,
                  label: 'متوسط النتيجة ${_scoreLabel(results.averageScore)}',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

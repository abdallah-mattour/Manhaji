part of '../teacher_quizzes_screen.dart';

class _QuestionPickerPanel extends StatelessWidget {
  const _QuestionPickerPanel({
    required this.isLoading,
    required this.error,
    required this.subjectSelected,
    required this.questions,
    required this.selectedQuestionIds,
    required this.onToggle,
    required this.onRetry,
    required this.randomCount,
    required this.onRandomCountChanged,
    required this.onRandomSelect,
    required this.randomError,
  });

  static const List<int> _randomCountChoices = [5, 10, 15, 20];

  final bool isLoading;
  final String? error;
  final bool subjectSelected;
  final List<QuestionBankItem> questions;
  final Set<int> selectedQuestionIds;
  final ValueChanged<QuestionBankItem> onToggle;
  final VoidCallback? onRetry;
  final int randomCount;
  final ValueChanged<int> onRandomCountChanged;
  final VoidCallback? onRandomSelect;
  final String? randomError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'الأسئلة المتاحة',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
          if (subjectSelected) ...[
            const SizedBox(height: AppTheme.space3),
            _buildRandomControls(),
          ],
          const SizedBox(height: AppTheme.space3),
          // The random controls take vertical space, so the list shrinks to
          // keep the panel inside the dialog's bounded height.
          SizedBox(
            height: subjectSelected ? 310 : 430,
            child: _buildBody(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRandomControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppTheme.space2,
          runSpacing: AppTheme.space2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final count in _randomCountChoices)
              ChoiceChip(
                key: Key('teacher_quiz_random_count_$count'),
                label: Text('$count'),
                selected: randomCount == count,
                onSelected: (_) => onRandomCountChanged(count),
              ),
            OutlinedButton.icon(
              key: const Key('teacher_quiz_random_button'),
              onPressed: onRandomSelect,
              icon: const Icon(Icons.shuffle_rounded),
              label: const Text('اختيار عشوائي'),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.space2),
        const Text(
          'يتم الاختيار من الأسئلة المعروضة حسب المادة والدرس',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.textGray,
          ),
        ),
        if (randomError != null) ...[
          const SizedBox(height: AppTheme.space2),
          Text(
            randomError!,
            key: const Key('teacher_quiz_random_error'),
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryRed,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (!subjectSelected) {
      return const _InlineEmptyState(
        icon: Icons.menu_book_rounded,
        message: 'اختر مادة لعرض أسئلتها',
      );
    }
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: AppTheme.textGray,
              ),
            ),
            const SizedBox(height: AppTheme.space3),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }
    if (questions.isEmpty) {
      return const _InlineEmptyState(
        icon: Icons.inbox_rounded,
        message: 'لا توجد أسئلة متاحة لهذه المادة',
      );
    }
    return ListView.separated(
      itemCount: questions.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppTheme.space3),
      itemBuilder: (context, index) {
        final question = questions[index];
        final selected = selectedQuestionIds.contains(question.id);
        return _QuestionRow(
          question: question,
          selected: selected,
          onPressed: () => onToggle(question),
        );
      },
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.question,
    required this.selected,
    required this.onPressed,
  });

  final QuestionBankItem question;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space3),
      decoration: BoxDecoration(
        color: selected ? AppTheme.infoContainer : AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: selected ? AppTheme.info : AppTheme.surfaceMuted,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: selected ? 'إزالة السؤال' : 'إضافة السؤال',
            onPressed: onPressed,
            icon: Icon(
              selected ? Icons.remove_circle_rounded : Icons.add_circle_rounded,
              color: selected ? AppTheme.primaryRed : AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(width: AppTheme.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.questionText,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppTheme.space2),
                Wrap(
                  spacing: AppTheme.space2,
                  runSpacing: AppTheme.space2,
                  children: [
                    _InfoChip(
                      icon: Icons.menu_book_rounded,
                      label: _fallback(question.lessonTitle),
                    ),
                    _InfoChip(
                      icon: Icons.category_rounded,
                      label: _questionTypeLabel(question.type),
                    ),
                    _InfoChip(
                      icon: Icons.stacked_bar_chart_rounded,
                      label: 'مستوى ${question.difficultyLevel}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedQuestionsPanel extends StatelessWidget {
  const _SelectedQuestionsPanel({
    required this.questions,
    required this.onRemove,
  });

  final List<QuestionBankItem> questions;
  final ValueChanged<QuestionBankItem> onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الأسئلة المختارة (${questions.length})',
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: AppTheme.space3),
          SizedBox(
            height: 430,
            child: questions.isEmpty
                ? const _InlineEmptyState(
                    icon: Icons.playlist_add_rounded,
                    message: 'لم تختر أي سؤال بعد',
                  )
                : ListView.separated(
                    itemCount: questions.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: AppTheme.surfaceMuted),
                    itemBuilder: (context, index) {
                      final question = questions[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          question.questionText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'إزالة',
                          onPressed: () => onRemove(question),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

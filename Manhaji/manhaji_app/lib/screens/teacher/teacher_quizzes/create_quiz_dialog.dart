part of '../teacher_quizzes_screen.dart';

class _CreateTeacherQuizDialog extends StatefulWidget {
  const _CreateTeacherQuizDialog();

  @override
  State<_CreateTeacherQuizDialog> createState() =>
      _CreateTeacherQuizDialogState();
}

class _CreateTeacherQuizDialogState extends State<_CreateTeacherQuizDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedQuestionIds = <int>{};
  final Map<int, QuestionBankItem> _selectedQuestions = {};
  int? _subjectId;
  int? _lessonId;
  String _query = '';
  int _randomCount = 10;
  String? _randomError;

  @override
  void dispose() {
    _titleController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.all(AppTheme.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180, maxHeight: 820),
          child: Consumer<TeacherProvider>(
            builder: (context, provider, _) {
              final subjects = provider.assignedSubjects ?? const [];
              final bank = provider.quizQuestionBank;
              final lessons = bank?.lessons ?? const <LessonSummary>[];
              final questions = _filteredQuestions(bank?.questions ?? const []);
              final canSave =
                  _titleController.text.trim().isNotEmpty &&
                  _subjectId != null &&
                  _selectedQuestionIds.isNotEmpty &&
                  !provider.isCreatingTeacherQuiz;

              return Column(
                children: [
                  _DialogHeader(onClose: () => Navigator.of(context).pop()),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 900;
                        final controls = _CreateControls(
                          titleController: _titleController,
                          subjects: subjects,
                          lessons: lessons,
                          subjectId: _subjectId,
                          lessonId: _lessonId,
                          searchController: _searchController,
                          onSubjectChanged: (value) =>
                              _onSubjectChanged(provider, value),
                          onLessonChanged: (value) =>
                              setState(() => _lessonId = value),
                          onSearchChanged: (value) =>
                              setState(() => _query = value),
                          onTitleChanged: (_) => setState(() {}),
                        );
                        final picker = _QuestionPickerPanel(
                          isLoading: provider.isQuizQuestionBankLoading,
                          error: provider.quizQuestionBankError,
                          subjectSelected: _subjectId != null,
                          questions: questions,
                          selectedQuestionIds: _selectedQuestionIds,
                          onToggle: _toggleQuestion,
                          onRetry: _subjectId == null
                              ? null
                              : () =>
                                    provider.loadQuizQuestionBank(_subjectId!),
                          randomCount: _randomCount,
                          onRandomCountChanged: (count) => setState(() {
                            _randomCount = count;
                            _randomError = null;
                          }),
                          onRandomSelect: questions.isEmpty
                              ? null
                              : () => _randomSelect(questions),
                          randomError: _randomError,
                        );
                        final selected = _SelectedQuestionsPanel(
                          questions: _selectedQuestions.values.toList(),
                          onRemove: _removeQuestion,
                        );

                        if (!wide) {
                          return ListView(
                            padding: const EdgeInsets.all(AppTheme.space5),
                            children: [
                              controls,
                              const SizedBox(height: AppTheme.space4),
                              picker,
                              const SizedBox(height: AppTheme.space4),
                              selected,
                            ],
                          );
                        }

                        return Padding(
                          padding: const EdgeInsets.all(AppTheme.space5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 310, child: controls),
                              const SizedBox(width: AppTheme.space4),
                              Expanded(child: picker),
                              const SizedBox(width: AppTheme.space4),
                              SizedBox(width: 300, child: selected),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  _DialogActions(
                    canSave: canSave,
                    isSaving: provider.isCreatingTeacherQuiz,
                    error: provider.createTeacherQuizError,
                    onCancel: () => Navigator.of(context).pop(),
                    onSave: () => _save(provider),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<QuestionBankItem> _filteredQuestions(List<QuestionBankItem> questions) {
    final query = _query.trim().toLowerCase();
    return questions.where((question) {
      final lessonMatches = _lessonId == null || question.lessonId == _lessonId;
      final queryMatches =
          query.isEmpty ||
          [
            question.questionText,
            question.lessonTitle,
            question.type,
          ].whereType<String>().join(' ').toLowerCase().contains(query);
      return lessonMatches && queryMatches;
    }).toList();
  }

  void _onSubjectChanged(TeacherProvider provider, int? value) {
    setState(() {
      _subjectId = value;
      _lessonId = null;
      _selectedQuestionIds.clear();
      _selectedQuestions.clear();
      _query = '';
      _randomError = null;
      _searchController.clear();
    });
    if (value != null) {
      provider.loadQuizQuestionBank(value);
    }
  }

  Future<void> _randomSelect(List<QuestionBankItem> visible) async {
    if (visible.isEmpty) return;
    if (_randomCount > visible.length) {
      setState(() => _randomError = 'عدد الأسئلة المتاحة أقل من العدد المطلوب');
      return;
    }
    if (_selectedQuestionIds.isNotEmpty) {
      final confirmed = await _confirmReplaceSelection();
      if (confirmed != true || !mounted) return;
    }
    final shuffled = List<QuestionBankItem>.of(visible)..shuffle();
    final picked = shuffled.take(_randomCount);
    setState(() {
      _randomError = null;
      _selectedQuestionIds.clear();
      _selectedQuestions.clear();
      for (final question in picked) {
        _selectedQuestionIds.add(question.id);
        _selectedQuestions[question.id] = question;
      }
    });
  }

  Future<bool?> _confirmReplaceSelection() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'استبدال الأسئلة المختارة؟',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w900),
          ),
          content: const Text(
            'سيتم استبدال الأسئلة المختارة حالياً بأسئلة عشوائية جديدة',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              key: const Key('teacher_quiz_random_replace_confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('استبدال'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleQuestion(QuestionBankItem question) {
    setState(() {
      if (_selectedQuestionIds.contains(question.id)) {
        _selectedQuestionIds.remove(question.id);
        _selectedQuestions.remove(question.id);
      } else {
        _selectedQuestionIds.add(question.id);
        _selectedQuestions[question.id] = question;
      }
    });
  }

  void _removeQuestion(QuestionBankItem question) {
    setState(() {
      _selectedQuestionIds.remove(question.id);
      _selectedQuestions.remove(question.id);
    });
  }

  Future<void> _save(TeacherProvider provider) async {
    if (_subjectId == null || provider.isCreatingTeacherQuiz) return;
    final ok = await provider.createTeacherQuiz(
      title: _titleController.text.trim(),
      subjectId: _subjectId!,
      lessonId: _lessonId,
      questionIds: _selectedQuestionIds.toList(),
    );
    if (!mounted) return;
    if (ok) Navigator.of(context).pop();
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.onClose});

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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إنشاء اختبار جديد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
                SizedBox(height: AppTheme.space1),
                Text(
                  'اختر الأسئلة من بنك الأسئلة الخاص بموادك',
                  style: TextStyle(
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

class _CreateControls extends StatelessWidget {
  const _CreateControls({
    required this.titleController,
    required this.subjects,
    required this.lessons,
    required this.subjectId,
    required this.lessonId,
    required this.searchController,
    required this.onSubjectChanged,
    required this.onLessonChanged,
    required this.onSearchChanged,
    required this.onTitleChanged,
  });

  final TextEditingController titleController;
  final List<SubjectSummary> subjects;
  final List<LessonSummary> lessons;
  final int? subjectId;
  final int? lessonId;
  final TextEditingController searchController;
  final ValueChanged<int?> onSubjectChanged;
  final ValueChanged<int?> onLessonChanged;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onTitleChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('teacher_quiz_title_field'),
            controller: titleController,
            onChanged: onTitleChanged,
            decoration: const InputDecoration(
              labelText: 'عنوان الاختبار',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
          const SizedBox(height: AppTheme.space4),
          DropdownButtonFormField<int>(
            key: const Key('teacher_quiz_subject_dropdown'),
            initialValue: subjectId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'المادة',
              prefixIcon: Icon(Icons.menu_book_rounded),
            ),
            items: [
              for (final subject in subjects)
                DropdownMenuItem(
                  value: subject.id,
                  child: Text(
                    '${subject.name} - ${_gradeLabel(subject.gradeLevel)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: subjects.isEmpty ? null : onSubjectChanged,
          ),
          const SizedBox(height: AppTheme.space4),
          DropdownButtonFormField<int?>(
            key: ValueKey('teacher_quiz_lesson_dropdown_$subjectId'),
            initialValue: lessonId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'الدرس',
              prefixIcon: Icon(Icons.filter_list_rounded),
            ),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('كل الدروس'),
              ),
              for (final lesson in lessons)
                DropdownMenuItem<int?>(
                  value: lesson.id,
                  child: Text(
                    lesson.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: subjectId == null ? null : onLessonChanged,
          ),
          const SizedBox(height: AppTheme.space4),
          TextField(
            key: const Key('teacher_quiz_question_search_field'),
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: const InputDecoration(
              labelText: 'بحث في الأسئلة',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.canSave,
    required this.isSaving,
    required this.error,
    required this.onCancel,
    required this.onSave,
  });

  final bool canSave;
  final bool isSaving;
  final String? error;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.surfaceMuted)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              error ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: AppTheme.error,
              ),
            ),
          ),
          TextButton(
            onPressed: isSaving ? null : onCancel,
            child: const Text('إلغاء'),
          ),
          const SizedBox(width: AppTheme.space3),
          FilledButton.icon(
            onPressed: canSave ? onSave : null,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_rounded),
            label: Text(isSaving ? 'جار الحفظ' : 'حفظ الاختبار'),
          ),
        ],
      ),
    );
  }
}

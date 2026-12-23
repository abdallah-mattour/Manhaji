part of '../teacher_quizzes_screen.dart';

enum _AssignmentMode { allVisible, selectedStudents }

enum _DeadlineChoice { hours24, hours48, custom }

class _PublishQuizDialog extends StatefulWidget {
  const _PublishQuizDialog({required this.quiz});

  final TeacherQuizSummary quiz;

  @override
  State<_PublishQuizDialog> createState() => _PublishQuizDialogState();
}

class _PublishQuizDialogState extends State<_PublishQuizDialog> {
  final TextEditingController _maxAttemptsController = TextEditingController(
    text: '1',
  );
  final Set<int> _selectedStudentIds = <int>{};
  _AssignmentMode _mode = _AssignmentMode.allVisible;
  _DeadlineChoice _deadline = _DeadlineChoice.hours24;
  DateTime? _customDueAt;
  String? _localError;

  @override
  void dispose() {
    _maxAttemptsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.all(AppTheme.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 760),
          child: Consumer<TeacherProvider>(
            builder: (context, provider, _) {
              final subject = _subjectForQuiz(
                provider.assignedSubjects ?? const [],
                widget.quiz,
              );
              final gradeLevel = subject?.gradeLevel;
              final students = _studentsForGrade(
                provider.students ?? const [],
                gradeLevel,
              );
              final canPublish =
                  !provider.isPublishingTeacherQuiz &&
                  gradeLevel != null &&
                  _validMaxAttempts != null &&
                  (_mode == _AssignmentMode.allVisible ||
                      _selectedStudentIds.isNotEmpty) &&
                  (_deadline != _DeadlineChoice.custom || _customDueAt != null);

              return Column(
                children: [
                  _PublishDialogHeader(
                    onClose: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppTheme.space5),
                      children: [
                        _PublishQuizSummary(
                          quiz: widget.quiz,
                          gradeLevel: gradeLevel,
                        ),
                        const SizedBox(height: AppTheme.space4),
                        _PublishSection(
                          title: 'طريقة التعيين',
                          child: Column(
                            children: [
                              _ChoiceTile<_AssignmentMode>(
                                key: const Key('teacher_quiz_assign_all_radio'),
                                value: _AssignmentMode.allVisible,
                                selected: _mode == _AssignmentMode.allVisible,
                                enabled: !provider.isPublishingTeacherQuiz,
                                onSelected: _setMode,
                                title: 'كل الطلاب المتاحين',
                                subtitle:
                                    'سيتم تعيين الاختبار لجميع الطلاب المتاحين ضمن نطاق المادة والصف',
                              ),
                              _ChoiceTile<_AssignmentMode>(
                                key: const Key(
                                  'teacher_quiz_assign_selected_radio',
                                ),
                                value: _AssignmentMode.selectedStudents,
                                selected:
                                    _mode == _AssignmentMode.selectedStudents,
                                enabled: !provider.isPublishingTeacherQuiz,
                                onSelected: _setMode,
                                title: 'طلاب محددون',
                                subtitle: 'اختر من الطلاب المتاحين لهذا المعلم',
                              ),
                              if (_mode == _AssignmentMode.selectedStudents)
                                _StudentSelectionPanel(
                                  isLoading:
                                      provider.isLoading &&
                                      provider.students == null,
                                  error: provider.error,
                                  students: students,
                                  selectedIds: _selectedStudentIds,
                                  onToggle: _toggleStudent,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.space4),
                        _PublishSection(
                          title: 'موعد التسليم',
                          child: Column(
                            children: [
                              _ChoiceTile<_DeadlineChoice>(
                                key: const Key('teacher_quiz_due_24_radio'),
                                value: _DeadlineChoice.hours24,
                                selected: _deadline == _DeadlineChoice.hours24,
                                enabled: !provider.isPublishingTeacherQuiz,
                                onSelected: _setDeadline,
                                title: 'خلال 24 ساعة',
                              ),
                              _ChoiceTile<_DeadlineChoice>(
                                key: const Key('teacher_quiz_due_48_radio'),
                                value: _DeadlineChoice.hours48,
                                selected: _deadline == _DeadlineChoice.hours48,
                                enabled: !provider.isPublishingTeacherQuiz,
                                onSelected: _setDeadline,
                                title: 'خلال 48 ساعة',
                              ),
                              _ChoiceTile<_DeadlineChoice>(
                                key: const Key('teacher_quiz_due_custom_radio'),
                                value: _DeadlineChoice.custom,
                                selected: _deadline == _DeadlineChoice.custom,
                                enabled: !provider.isPublishingTeacherQuiz,
                                onSelected: _setDeadline,
                                title: 'تاريخ مخصص',
                              ),
                              if (_deadline == _DeadlineChoice.custom)
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: OutlinedButton.icon(
                                    key: const Key(
                                      'teacher_quiz_custom_due_button',
                                    ),
                                    onPressed: provider.isPublishingTeacherQuiz
                                        ? null
                                        : _pickCustomDueDate,
                                    icon: const Icon(
                                      Icons.calendar_month_rounded,
                                    ),
                                    label: Text(
                                      _customDueAt == null
                                          ? 'اختيار التاريخ'
                                          : _formatDate(
                                              _customDueAt!.toIso8601String(),
                                            ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.space4),
                        _PublishSection(
                          title: 'عدد المحاولات',
                          child: TextField(
                            key: const Key('teacher_quiz_max_attempts_field'),
                            controller: _maxAttemptsController,
                            enabled: !provider.isPublishingTeacherQuiz,
                            keyboardType: TextInputType.number,
                            onChanged: (_) =>
                                setState(() => _localError = null),
                            decoration: const InputDecoration(
                              labelText: 'الحد الأقصى للمحاولات',
                              prefixIcon: Icon(Icons.repeat_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PublishDialogActions(
                    canPublish: canPublish,
                    isPublishing: provider.isPublishingTeacherQuiz,
                    error: _localError ?? provider.publishTeacherQuizError,
                    onCancel: () => Navigator.of(context).pop(),
                    onPublish: () => _publish(provider, gradeLevel),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  int? get _validMaxAttempts {
    final value = int.tryParse(_maxAttemptsController.text.trim());
    if (value == null || value <= 0) return null;
    return value;
  }

  DateTime? get _dueAt {
    final now = DateTime.now();
    return switch (_deadline) {
      _DeadlineChoice.hours24 => now.add(const Duration(hours: 24)),
      _DeadlineChoice.hours48 => now.add(const Duration(hours: 48)),
      _DeadlineChoice.custom => _customDueAt,
    };
  }

  void _setMode(_AssignmentMode? value) {
    if (value == null) return;
    setState(() {
      _mode = value;
      _localError = null;
    });
    if (value == _AssignmentMode.selectedStudents) {
      context.read<TeacherProvider>().loadStudents();
    }
  }

  void _setDeadline(_DeadlineChoice? value) {
    if (value == null) return;
    setState(() {
      _deadline = value;
      _localError = null;
    });
  }

  void _toggleStudent(int studentId) {
    setState(() {
      if (_selectedStudentIds.contains(studentId)) {
        _selectedStudentIds.remove(studentId);
      } else {
        _selectedStudentIds.add(studentId);
      }
      _localError = null;
    });
  }

  Future<void> _pickCustomDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _customDueAt = DateTime(picked.year, picked.month, picked.day, 23, 59);
      _localError = null;
    });
  }

  Future<void> _publish(TeacherProvider provider, int? gradeLevel) async {
    if (gradeLevel == null) {
      setState(() => _localError = 'تعذر تحديد صف المادة لهذا الاختبار');
      return;
    }
    final maxAttempts = _validMaxAttempts;
    if (maxAttempts == null) {
      setState(() => _localError = 'أدخل عدد محاولات صحيح');
      return;
    }
    if (_mode == _AssignmentMode.selectedStudents &&
        _selectedStudentIds.isEmpty) {
      setState(() => _localError = 'اختر طالبًا واحدًا على الأقل');
      return;
    }
    final dueAt = _dueAt;
    if (dueAt == null) {
      setState(() => _localError = 'اختر موعد التسليم');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await provider.publishTeacherQuiz(
      quizId: widget.quiz.id,
      gradeLevel: gradeLevel,
      dueAt: dueAt,
      maxAttempts: maxAttempts,
      studentIds: _mode == _AssignmentMode.selectedStudents
          ? _selectedStudentIds.toList()
          : null,
    );
    if (!mounted) return;
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('تم نشر الاختبار بنجاح')),
      );
    }
  }
}

class _PublishDialogHeader extends StatelessWidget {
  const _PublishDialogHeader({required this.onClose});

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
            child: Text(
              'نشر الاختبار للطلاب',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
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

class _PublishQuizSummary extends StatelessWidget {
  const _PublishQuizSummary({required this.quiz, required this.gradeLevel});

  final TeacherQuizSummary quiz;
  final int? gradeLevel;

  @override
  Widget build(BuildContext context) {
    final grade = gradeLevel;
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: AppTheme.surfaceMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            quiz.title.isEmpty ? 'اختبار بدون عنوان' : quiz.title,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: AppTheme.space2),
          Wrap(
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              _InfoChip(
                icon: Icons.menu_book_rounded,
                label: _fallback(quiz.subjectName),
              ),
              _InfoChip(
                icon: Icons.school_rounded,
                label: grade == null ? 'الصف غير متوفر' : _gradeLabel(grade),
              ),
              _InfoChip(
                icon: Icons.help_outline_rounded,
                label: '${quiz.questionCount} سؤال',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PublishSection extends StatelessWidget {
  const _PublishSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: AppTheme.space3),
          child,
        ],
      ),
    );
  }
}

class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({
    super.key,
    required this.value,
    required this.selected,
    required this.enabled,
    required this.onSelected,
    required this.title,
    this.subtitle,
  });

  final T value;
  final bool selected;
  final bool enabled;
  final ValueChanged<T?> onSelected;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.primaryTerracotta : AppTheme.textGray;
    return InkWell(
      onTap: enabled ? () => onSelected(value) : null,
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.space3,
          vertical: AppTheme.space2,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryTerracotta.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          border: Border.all(
            color: selected
                ? AppTheme.primaryTerracotta.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: enabled ? color : AppTheme.textLight,
            ),
            const SizedBox(width: AppTheme.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w900,
                      color: enabled ? AppTheme.textDark : AppTheme.textLight,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppTheme.space1),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: enabled ? AppTheme.textGray : AppTheme.textLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentSelectionPanel extends StatelessWidget {
  const _StudentSelectionPanel({
    required this.isLoading,
    required this.error,
    required this.students,
    required this.selectedIds,
    required this.onToggle,
  });

  final bool isLoading;
  final String? error;
  final List<ClassStudentSummary> students;
  final Set<int> selectedIds;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.space4),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(AppTheme.space3),
        child: Text(
          error!,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
            color: AppTheme.error,
          ),
        ),
      );
    }
    if (students.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppTheme.space3),
        child: Text(
          'لا توجد بيانات طلاب متاحة لهذا الصف',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
            color: AppTheme.textGray,
          ),
        ),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 220),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
          return CheckboxListTile(
            value: selectedIds.contains(student.studentId),
            onChanged: (_) => onToggle(student.studentId),
            title: Text(student.fullName),
            subtitle: Text(_gradeLabel(student.gradeLevel)),
          );
        },
      ),
    );
  }
}

class _PublishDialogActions extends StatelessWidget {
  const _PublishDialogActions({
    required this.canPublish,
    required this.isPublishing,
    required this.error,
    required this.onCancel,
    required this.onPublish,
  });

  final bool canPublish;
  final bool isPublishing;
  final String? error;
  final VoidCallback onCancel;
  final VoidCallback onPublish;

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
            onPressed: isPublishing ? null : onCancel,
            child: const Text('إلغاء'),
          ),
          const SizedBox(width: AppTheme.space3),
          FilledButton.icon(
            key: const Key('teacher_quiz_publish_submit'),
            onPressed: canPublish ? onPublish : null,
            icon: isPublishing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.publish_rounded),
            label: Text(isPublishing ? 'جار النشر' : 'نشر الاختبار'),
          ),
        ],
      ),
    );
  }
}

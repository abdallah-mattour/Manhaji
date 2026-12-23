part of '../manage_users_screen.dart';

class _TeacherAssignmentsDialog extends StatefulWidget {
  const _TeacherAssignmentsDialog({required this.teacher});

  final UserSummary teacher;

  @override
  State<_TeacherAssignmentsDialog> createState() =>
      _TeacherAssignmentsDialogState();
}

class _TeacherAssignmentsDialogState extends State<_TeacherAssignmentsDialog> {
  final Set<int> _selectedSubjectIds = <int>{};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _load();
    });
  }

  Future<void> _load() async {
    final provider = context.read<AdminProvider>();
    await provider.loadAssignmentSubjects();
    if (provider.assignmentSubjects == null) {
      if (mounted) setState(() => _loaded = true);
      return;
    }
    await provider.loadTeacherAssignments(widget.teacher.userId);
    if (!mounted) return;
    setState(() {
      _selectedSubjectIds
        ..clear()
        ..addAll(
          (provider.teacherAssignments ?? const [])
              .where((assignment) => assignment.isActive)
              .map((assignment) => assignment.subjectId),
        );
      _loaded = true;
    });
  }

  Future<void> _save() async {
    if (_selectedSubjectIds.isEmpty) {
      _showSnack('اختر مادة واحدة على الأقل للمعلم');
      return;
    }

    final provider = context.read<AdminProvider>();
    final subjects = provider.assignmentSubjects ?? const [];
    final payloads = _selectedSubjectIds
        .map((subjectId) {
          final subject = subjects
              .where((candidate) => candidate.id == subjectId)
              .firstOrNull;
          return subject == null
              ? null
              : TeacherAssignmentPayload(
                  subjectId: subject.id,
                  gradeLevel: subject.gradeLevel,
                );
        })
        .whereType<TeacherAssignmentPayload>()
        .toList(growable: false);

    if (payloads.isEmpty) {
      _showSnack('تعذر تحديد المواد المختارة');
      return;
    }

    final ok = await provider.saveTeacherAssignments(
      widget.teacher.userId,
      payloads,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      _showSnack(provider.assignmentError ?? 'فشل حفظ مواد المعلم');
    }
  }

  void _toggleSubject(SubjectSummary subject, bool selected) {
    setState(() {
      if (selected) {
        _selectedSubjectIds.add(subject.id);
      } else {
        _selectedSubjectIds.remove(subject.id);
      }
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final loading = provider.isLoadingAssignments && !_loaded;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.all(AppTheme.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 760),
          child: Column(
            children: [
              _DialogHeader(
                title: 'إدارة مواد المعلم',
                subtitle: widget.teacher.fullName,
                onClose: () => Navigator.pop(context, false),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.space5),
                  child: _SubjectAssignmentPicker(
                    title: 'المواد المخصصة',
                    subjects: provider.assignmentSubjects,
                    selectedSubjectIds: _selectedSubjectIds,
                    isLoading: loading,
                    error: provider.assignmentError,
                    onRetry: _load,
                    onToggle: _toggleSubject,
                  ),
                ),
              ),
              _DialogActions(
                primaryLabel: 'حفظ المواد',
                isBusy: provider.isMutating,
                onCancel: () => Navigator.pop(context, false),
                onSubmit: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectAssignmentPicker extends StatelessWidget {
  const _SubjectAssignmentPicker({
    required this.title,
    required this.subjects,
    required this.selectedSubjectIds,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.onToggle,
  });

  final String title;
  final List<SubjectSummary>? subjects;
  final Set<int> selectedSubjectIds;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final void Function(SubjectSummary subject, bool selected) onToggle;

  @override
  Widget build(BuildContext context) {
    if (isLoading && subjects == null) {
      return const _InlineState(
        icon: Icons.hourglass_top_rounded,
        title: 'جاري تحميل المواد',
        message: 'يتم جلب المواد من الخادم.',
      );
    }

    if (error != null && subjects == null) {
      return _InlineState(
        icon: Icons.cloud_off_rounded,
        title: 'تعذر تحميل المواد',
        message: error!,
        actionLabel: 'إعادة المحاولة',
        onAction: onRetry,
      );
    }

    final list = subjects ?? const <SubjectSummary>[];
    if (list.isEmpty) {
      return const _InlineState(
        icon: Icons.menu_book_outlined,
        title: 'لا توجد مواد متاحة',
        message: 'لن يمكن إنشاء معلم قبل توفر مواد من الخادم.',
      );
    }

    final grouped = <int, List<SubjectSummary>>{};
    for (final subject in list) {
      grouped.putIfAbsent(subject.gradeLevel, () => []).add(subject);
    }
    final grades = grouped.keys.toList()..sort();

    return _Panel(
      title: title,
      subtitle: 'المحدد حالياً: ${selectedSubjectIds.length}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final grade in grades) ...[
            Text(
              _gradeLabel(grade),
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: AppTheme.space2),
            Wrap(
              spacing: AppTheme.space2,
              runSpacing: AppTheme.space2,
              children: [
                for (final subject in grouped[grade]!)
                  _SubjectChoice(
                    subject: subject,
                    selected: selectedSubjectIds.contains(subject.id),
                    onChanged: (selected) => onToggle(subject, selected),
                  ),
              ],
            ),
            const SizedBox(height: AppTheme.space4),
          ],
        ],
      ),
    );
  }
}

class _SubjectChoice extends StatelessWidget {
  const _SubjectChoice({
    required this.subject,
    required this.selected,
    required this.onChanged,
  });

  final SubjectSummary subject;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: selected,
      showCheckmark: true,
      selectedColor: AppTheme.primaryGreen.withValues(alpha: 0.18),
      backgroundColor: AppTheme.surfaceSubtle,
      side: BorderSide(
        color: selected
            ? AppTheme.primaryGreen.withValues(alpha: 0.45)
            : AppTheme.surfaceMuted,
      ),
      label: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: Text(
          '${subject.name} - ${_gradeLabel(subject.gradeLevel)}',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w800,
            color: selected ? AppTheme.primaryGreenDeep : AppTheme.textDark,
          ),
        ),
      ),
      onSelected: onChanged,
    );
  }
}

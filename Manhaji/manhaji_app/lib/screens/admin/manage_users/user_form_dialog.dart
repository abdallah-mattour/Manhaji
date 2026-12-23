part of '../manage_users_screen.dart';

class _UserFormDialog extends StatefulWidget {
  const _UserFormDialog({required this.role, this.editing});

  final String role;
  final UserSummary? editing;

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  final TextEditingController _password = TextEditingController();
  final TextEditingController _department = TextEditingController();
  final Set<int> _selectedSubjectIds = <int>{};
  int? _gradeLevel;
  int? _assignedGrade;
  int? _selectedParentId;
  bool _isActive = true;

  bool get _isEdit => widget.editing != null;
  bool get _isStudent => widget.role == 'STUDENT';
  bool get _isTeacher => widget.role == 'TEACHER';

  @override
  void initState() {
    super.initState();
    final user = widget.editing;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _gradeLevel = user?.gradeLevel;
    _isActive = user?.isActive ?? true;
    if (_isTeacher && user != null) {
      _department.text = user.department ?? '';
      _assignedGrade = user.assignedGrade;
    }
    if (_isStudent) {
      _selectedParentId = user?.parentId;
    }

    if (_isTeacher && !_isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AdminProvider>().loadAssignmentSubjects();
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _department.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final hasContact =
        _email.text.trim().isNotEmpty || _phone.text.trim().isNotEmpty;
    if (!hasContact) {
      _showSnack('أدخل البريد أو الهاتف على الأقل');
      return;
    }

    final provider = context.read<AdminProvider>();
    final assignmentSubjects = provider.assignmentSubjects ?? const [];
    final teacherAssignments = _selectedSubjectIds
        .map((subjectId) {
          final subject = assignmentSubjects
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

    if (_isTeacher && !_isEdit && teacherAssignments.isEmpty) {
      _showSnack('اختر مادة واحدة على الأقل للمعلم');
      return;
    }

    bool ok;
    if (_isEdit) {
      ok = await provider.updateUser(
        widget.editing!.userId,
        fullName: _name.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        password: _password.text.trim().isEmpty ? null : _password.text.trim(),
        isActive: _isActive,
        gradeLevel: _isStudent ? _gradeLevel : null,
        department: _isTeacher && _department.text.trim().isNotEmpty
            ? _department.text.trim()
            : null,
        assignedGrade: _isTeacher ? _assignedGrade : null,
      );
      if (ok && _isStudent) {
        final originalParentId = widget.editing!.parentId;
        if (_selectedParentId != originalParentId) {
          ok = await provider.linkStudentToParent(
            widget.editing!.userId,
            _selectedParentId,
          );
        }
      }
    } else {
      ok = await provider.createUser(
        fullName: _name.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        password: _password.text.trim(),
        role: widget.role,
        gradeLevel: _isStudent ? _gradeLevel : null,
        department: _isTeacher && _department.text.trim().isNotEmpty
            ? _department.text.trim()
            : null,
        assignedGrade: _isTeacher ? _assignedGrade : null,
        teacherAssignments: _isTeacher ? teacherAssignments : null,
      );
    }

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      _showSnack(provider.error ?? 'فشل الحفظ');
    }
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
    final mutating = provider.isMutating;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.all(AppTheme.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 760),
          child: Column(
            children: [
              _DialogHeader(
                title: _dialogTitle,
                subtitle: _isTeacher && !_isEdit
                    ? 'يجب اختيار مادة واحدة على الأقل قبل إنشاء المعلم.'
                    : 'املأ البيانات المدعومة من الخادم.',
                onClose: () => Navigator.pop(context, false),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.space5),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TextField(
                          controller: _name,
                          label: 'الاسم الكامل',
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'أدخل الاسم'
                              : null,
                        ),
                        const SizedBox(height: AppTheme.space3),
                        _TextField(
                          controller: _email,
                          label: 'البريد الإلكتروني (اختياري)',
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: AppTheme.space3),
                        _TextField(
                          controller: _phone,
                          label: 'رقم الهاتف (اختياري)',
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: AppTheme.space3),
                        _TextField(
                          controller: _password,
                          label: _isEdit
                              ? 'كلمة مرور جديدة (اختياري)'
                              : 'كلمة المرور',
                          obscure: true,
                          validator: (value) {
                            if (_isEdit) return null;
                            if (value == null || value.length < 6) {
                              return 'كلمة المرور 6 أحرف فأكثر';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppTheme.space3),
                        if (_isStudent)
                          _GradeDropdown(
                            label: 'الصف',
                            value: _gradeLevel,
                            onChanged: (value) {
                              setState(() => _gradeLevel = value);
                            },
                          )
                        else if (_isTeacher) ...[
                          _TextField(
                            controller: _department,
                            label: 'القسم (اختياري)',
                          ),
                          const SizedBox(height: AppTheme.space3),
                          _GradeDropdown(
                            label: 'الصف المخصص (اختياري)',
                            value: _assignedGrade,
                            onChanged: (value) {
                              setState(() => _assignedGrade = value);
                            },
                            optional: true,
                          ),
                          if (!_isEdit) ...[
                            const SizedBox(height: AppTheme.space5),
                            _SubjectAssignmentPicker(
                              title: 'مواد المعلم',
                              subjects: provider.assignmentSubjects,
                              selectedSubjectIds: _selectedSubjectIds,
                              isLoading: provider.isLoadingAssignments,
                              error: provider.assignmentError,
                              onRetry: () {
                                provider.loadAssignmentSubjects();
                              },
                              onToggle: _toggleSubject,
                            ),
                          ],
                        ],
                        if (_isStudent && _isEdit) ...[
                          const SizedBox(height: AppTheme.space3),
                          _ParentDropdown(
                            parents:
                                provider.users
                                    ?.where((user) => user.role == 'PARENT')
                                    .toList() ??
                                const [],
                            value: _selectedParentId,
                            onChanged: (value) {
                              setState(() => _selectedParentId = value);
                            },
                          ),
                        ],
                        if (_isEdit) ...[
                          const SizedBox(height: AppTheme.space3),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'الحساب نشط',
                              style: TextStyle(fontFamily: 'Cairo'),
                            ),
                            value: _isActive,
                            activeThumbColor: AppTheme.primaryGreen,
                            onChanged: (value) {
                              setState(() => _isActive = value);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              _DialogActions(
                primaryLabel: _isEdit ? 'حفظ التعديلات' : 'إضافة',
                isBusy: mutating,
                onCancel: () => Navigator.pop(context, false),
                onSubmit: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _dialogTitle {
    if (_isEdit) {
      return switch (widget.role) {
        'STUDENT' => 'تعديل بيانات الطالب',
        'TEACHER' => 'تعديل بيانات المعلم',
        'PARENT' => 'تعديل بيانات ولي الأمر',
        _ => 'تعديل بيانات المستخدم',
      };
    }
    return switch (widget.role) {
      'STUDENT' => 'إضافة طالب جديد',
      'TEACHER' => 'إضافة معلم جديد',
      'PARENT' => 'إضافة ولي أمر جديد',
      _ => 'إضافة مستخدم جديد',
    };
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
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.obscure = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final bool obscure;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(fontFamily: 'Cairo'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Cairo'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
      ),
      validator: validator,
    );
  }
}

class _GradeDropdown extends StatelessWidget {
  const _GradeDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
    this.optional = false,
  });

  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    const grades = [1, 2, 3, 4, 5, 6];
    return DropdownButtonFormField<int>(
      initialValue: value,
      style: const TextStyle(fontFamily: 'Cairo', color: AppTheme.textDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Cairo'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
      ),
      items: [
        if (optional)
          const DropdownMenuItem<int>(
            value: null,
            child: Text('غير محدد', style: TextStyle(fontFamily: 'Cairo')),
          ),
        for (final grade in grades)
          DropdownMenuItem<int>(
            value: grade,
            child: Text(
              _gradeLabel(grade),
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
          ),
      ],
      onChanged: onChanged,
      validator: optional
          ? null
          : (value) => value == null ? 'اختر الصف' : null,
    );
  }
}

class _ParentDropdown extends StatelessWidget {
  const _ParentDropdown({
    required this.parents,
    required this.value,
    required this.onChanged,
  });

  final List<UserSummary> parents;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int?>(
      initialValue: value,
      style: const TextStyle(fontFamily: 'Cairo', color: AppTheme.textDark),
      decoration: InputDecoration(
        labelText: 'ولي الأمر',
        labelStyle: const TextStyle(fontFamily: 'Cairo'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('بدون ولي أمر', style: TextStyle(fontFamily: 'Cairo')),
        ),
        for (final parent in parents)
          DropdownMenuItem<int?>(
            value: parent.userId,
            child: Text(
              parent.fullName,
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

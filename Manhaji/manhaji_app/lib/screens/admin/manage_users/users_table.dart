part of '../manage_users_screen.dart';

class _UsersTablePanel extends StatelessWidget {
  const _UsersTablePanel({
    required this.users,
    required this.totalUsers,
    required this.parentChildrenCounts,
    required this.onEdit,
    required this.onDelete,
    required this.onManageAssignments,
    required this.onManageChildren,
  });

  final List<UserSummary> users;
  final int totalUsers;
  final Map<int, int> parentChildrenCounts;
  final void Function(UserSummary user) onEdit;
  final void Function(UserSummary user) onDelete;
  final void Function(UserSummary user) onManageAssignments;
  final void Function(UserSummary user) onManageChildren;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'جدول المستخدمين',
      subtitle: 'يعرض ${users.length} من أصل $totalUsers حساب.',
      child: users.isEmpty
          ? const _InlineState(
              icon: Icons.people_outline_rounded,
              title: 'لا توجد حسابات مطابقة',
              message: 'جرّب تغيير البحث أو التصفية.',
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 980) {
                  return Column(
                    children: [
                      for (final user in users)
                        _UserCard(
                          user: user,
                          childrenCount: parentChildrenCounts[user.userId],
                          onEdit: onEdit,
                          onDelete: onDelete,
                          onManageAssignments: onManageAssignments,
                          onManageChildren: onManageChildren,
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    const _UsersTableHeader(),
                    for (final user in users)
                      _UsersTableRow(
                        user: user,
                        childrenCount: parentChildrenCounts[user.userId],
                        onEdit: onEdit,
                        onDelete: onDelete,
                        onManageAssignments: onManageAssignments,
                        onManageChildren: onManageChildren,
                      ),
                  ],
                );
              },
            ),
    );
  }
}

class _UsersTableHeader extends StatelessWidget {
  const _UsersTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space4,
        vertical: AppTheme.space3,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: const Row(
        children: [
          Expanded(flex: 3, child: _HeaderText('المستخدم')),
          Expanded(flex: 2, child: _HeaderText('الدور')),
          Expanded(flex: 3, child: _HeaderText('التواصل')),
          Expanded(flex: 2, child: _HeaderText('تفاصيل')),
          SizedBox(width: 86, child: _HeaderText('الحالة')),
          SizedBox(width: 220, child: _HeaderText('إجراءات')),
        ],
      ),
    );
  }
}

class _UsersTableRow extends StatelessWidget {
  const _UsersTableRow({
    required this.user,
    required this.childrenCount,
    required this.onEdit,
    required this.onDelete,
    required this.onManageAssignments,
    required this.onManageChildren,
  });

  final UserSummary user;
  final int? childrenCount;
  final void Function(UserSummary user) onEdit;
  final void Function(UserSummary user) onDelete;
  final void Function(UserSummary user) onManageAssignments;
  final void Function(UserSummary user) onManageChildren;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space4,
        vertical: AppTheme.space3,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.surfaceSubtle)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: _UserIdentity(user: user)),
          Expanded(
            flex: 2,
            child: _StatusBadge(
              label: _roleLabel(user.role),
              color: _roleColor(user.role),
            ),
          ),
          Expanded(flex: 3, child: _CellText(_contactLabel(user))),
          Expanded(flex: 2, child: _CellText(_detailLabel(user, childrenCount: childrenCount))),
          SizedBox(
            width: 86,
            child: _StatusBadge(
              label: user.isActive ? 'نشط' : 'موقوف',
              color: user.isActive
                  ? AppTheme.primaryGreen
                  : AppTheme.primaryRed,
            ),
          ),
          SizedBox(
            width: 220,
            child: _UserActions(
              user: user,
              onEdit: onEdit,
              onDelete: onDelete,
              onManageAssignments: onManageAssignments,
              onManageChildren: onManageChildren,
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.childrenCount,
    required this.onEdit,
    required this.onDelete,
    required this.onManageAssignments,
    required this.onManageChildren,
  });

  final UserSummary user;
  final int? childrenCount;
  final void Function(UserSummary user) onEdit;
  final void Function(UserSummary user) onDelete;
  final void Function(UserSummary user) onManageAssignments;
  final void Function(UserSummary user) onManageChildren;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.space3),
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _UserIdentity(user: user),
          const SizedBox(height: AppTheme.space3),
          Wrap(
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              _StatusBadge(
                label: _roleLabel(user.role),
                color: _roleColor(user.role),
              ),
              _StatusBadge(
                label: user.isActive ? 'نشط' : 'موقوف',
                color: user.isActive
                    ? AppTheme.primaryGreen
                    : AppTheme.primaryRed,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.space2),
          _CellText(_contactLabel(user)),
          const SizedBox(height: AppTheme.space1),
          _CellText(_detailLabel(user, childrenCount: childrenCount)),
          const SizedBox(height: AppTheme.space3),
          _UserActions(
            user: user,
            onEdit: onEdit,
            onDelete: onDelete,
            onManageAssignments: onManageAssignments,
            onManageChildren: onManageChildren,
          ),
        ],
      ),
    );
  }
}

class _UserActions extends StatelessWidget {
  const _UserActions({
    required this.user,
    required this.onEdit,
    required this.onDelete,
    required this.onManageAssignments,
    required this.onManageChildren,
  });

  final UserSummary user;
  final void Function(UserSummary user) onEdit;
  final void Function(UserSummary user) onDelete;
  final void Function(UserSummary user) onManageAssignments;
  final void Function(UserSummary user) onManageChildren;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppTheme.space2,
      runSpacing: AppTheme.space2,
      children: [
        IconButton.filledTonal(
          tooltip: 'تعديل',
          icon: const Icon(Icons.edit_rounded),
          onPressed: () => onEdit(user),
        ),
        if (user.role == 'TEACHER')
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(120, 42),
              foregroundColor: AppTheme.primaryGreenDeep,
            ),
            onPressed: () => onManageAssignments(user),
            icon: const Icon(Icons.menu_book_rounded, size: 18),
            label: const Text(
              'إدارة المواد',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        if (user.role == 'PARENT')
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(120, 42),
              foregroundColor: AppTheme.primaryOrangeDeep,
            ),
            onPressed: () => onManageChildren(user),
            icon: const Icon(Icons.family_restroom_rounded, size: 18),
            label: const Text(
              'إدارة الأبناء',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        IconButton.filledTonal(
          tooltip: 'حذف',
          icon: const Icon(Icons.delete_outline_rounded),
          color: AppTheme.primaryRed,
          onPressed: () => onDelete(user),
        ),
      ],
    );
  }
}

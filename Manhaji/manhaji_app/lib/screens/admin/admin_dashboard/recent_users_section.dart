part of '../admin_dashboard_screen.dart';

class _RecentUsersPanel extends StatelessWidget {
  const _RecentUsersPanel({
    required this.users,
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  final List<UserSummary>? users;
  final bool isLoading;
  final String? error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'آخر المستخدمين المضافين',
      subtitle: 'مرتبة حسب تاريخ الإنشاء عندما يكون متاحاً.',
      trailing: users == null
          ? null
          : _StatusBadge(
              label: '${users!.length} حساب',
              color: AppTheme.primaryBlue,
            ),
      child: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (isLoading) {
      return const _InlineState(
        icon: Icons.hourglass_top_rounded,
        title: 'جاري تحميل المستخدمين',
        message: 'يتم جلب قائمة الحسابات من الخادم.',
      );
    }

    if (error != null) {
      return _InlineState(
        icon: Icons.cloud_off_rounded,
        title: 'تعذر تحميل المستخدمين',
        message: error!,
        actionLabel: 'إعادة المحاولة',
        onAction: () {
          onRetry();
        },
      );
    }

    final list = _sortUsersByCreatedAt(users ?? const []);
    if (list.isEmpty) {
      return const _InlineState(
        icon: Icons.people_outline_rounded,
        title: 'لا توجد بيانات مستخدمين',
        message: 'ستظهر الحسابات هنا بعد تحميلها من الخادم.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final visible = list.take(8).toList(growable: false);
            if (constraints.maxWidth < 720) {
              return Column(
                children: [
                  for (final user in visible) _CompactUserRow(user: user),
                ],
              );
            }
            return _UsersTable(users: visible);
          },
        ),
        const SizedBox(height: AppTheme.space4),
        TextButton.icon(
          key: const ValueKey('admin-dashboard-view-all-users'),
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.adminManageUsers),
          icon: const Icon(Icons.arrow_back_rounded, size: 18),
          label: const Text(
            'عرض كل المستخدمين',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w900),
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryBlue,
            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.08),
            minimumSize: const Size(0, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
          ),
        ),
      ],
    );
  }
}

List<UserSummary> _sortUsersByCreatedAt(List<UserSummary> users) {
  final sorted = users.toList(growable: false);
  sorted.sort((a, b) {
    final aDate = DateTime.tryParse(a.createdAt ?? '');
    final bDate = DateTime.tryParse(b.createdAt ?? '');
    if (aDate == null && bDate == null) return 0;
    if (aDate == null) return 1;
    if (bDate == null) return -1;
    return bDate.compareTo(aDate);
  });
  return sorted;
}

class _UsersTable extends StatelessWidget {
  const _UsersTable({required this.users});

  final List<UserSummary> users;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _UserTableHeader(),
        for (var i = 0; i < users.length; i++)
          _UserTableRow(user: users[i], striped: i.isOdd),
      ],
    );
  }
}

class _UserTableHeader extends StatelessWidget {
  const _UserTableHeader();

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
          Expanded(flex: 2, child: _HeaderText('آخر دخول')),
          SizedBox(width: 84, child: _HeaderText('الحالة')),
        ],
      ),
    );
  }
}

class _UserTableRow extends StatelessWidget {
  const _UserTableRow({required this.user, this.striped = false});

  final UserSummary user;
  final bool striped;

  @override
  Widget build(BuildContext context) {
    final color = _roleColor(user.role);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.space4,
        vertical: AppTheme.space3,
      ),
      decoration: BoxDecoration(
        color: striped
            ? AppTheme.surfaceSubtle.withValues(alpha: 0.55)
            : Colors.transparent,
        border: const Border(bottom: BorderSide(color: AppTheme.surfaceSubtle)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: _UserIdentity(user: user)),
          Expanded(
            flex: 2,
            child: _StatusBadge(label: _roleLabel(user.role), color: color),
          ),
          Expanded(flex: 3, child: _CellText(_contactLabel(user))),
          Expanded(
            flex: 2,
            child: _CellText(_formatDateTime(user.lastLoginAt)),
          ),
          SizedBox(
            width: 84,
            child: _StatusBadge(
              label: user.isActive ? 'نشط' : 'موقوف',
              color: user.isActive
                  ? AppTheme.primaryGreen
                  : AppTheme.primaryRed,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactUserRow extends StatelessWidget {
  const _CompactUserRow({required this.user});

  final UserSummary user;

  @override
  Widget build(BuildContext context) {
    final color = _roleColor(user.role);
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.space3),
      padding: const EdgeInsets.all(AppTheme.space4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UserIdentity(user: user),
          const SizedBox(height: AppTheme.space3),
          Wrap(
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              _StatusBadge(label: _roleLabel(user.role), color: color),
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
          _CellText('آخر دخول: ${_formatDateTime(user.lastLoginAt)}'),
        ],
      ),
    );
  }
}

class _UserIdentity extends StatelessWidget {
  const _UserIdentity({required this.user});

  final UserSummary user;

  @override
  Widget build(BuildContext context) {
    final color = _roleColor(user.role);
    final name = user.fullName.trim().isEmpty
        ? 'مستخدم بدون اسم'
        : user.fullName;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppTheme.radiusS),
          ),
          child: Icon(_roleIcon(user.role), color: color, size: 20),
        ),
        const SizedBox(width: AppTheme.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'ID ${user.userId}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textLight,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

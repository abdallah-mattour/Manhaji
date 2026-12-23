import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../models/admin_stats.dart';
import '../../models/admin_teacher_assignment.dart';
import '../../models/question_bank.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/staff_metric_card.dart';
import '../../widgets/staff_web_shell.dart';
import 'admin_shell_navigation.dart';

part 'manage_users/formatting.dart';
part 'manage_users/parent_children_dialog.dart';
part 'manage_users/shared_widgets.dart';
part 'manage_users/teacher_assignments_dialog.dart';
part 'manage_users/user_form_dialog.dart';
part 'manage_users/user_overview.dart';
part 'manage_users/users_table.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _roleFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider>().loadUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshUsers() => context.read<AdminProvider>().loadUsers();

  Future<void> _openCreateForm(String role) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _UserFormDialog(role: role),
    );
    if (result == true && mounted) {
      _snack('تمّ إضافة المستخدم');
      await _refreshUsers();
    }
  }

  Future<void> _openEditForm(UserSummary user) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _UserFormDialog(role: user.role, editing: user),
    );
    if (result == true && mounted) {
      _snack('تمّ تحديث المستخدم');
      await _refreshUsers();
    }
  }

  Future<void> _openTeacherAssignments(UserSummary user) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _TeacherAssignmentsDialog(teacher: user),
    );
    if (result == true && mounted) {
      _snack('تمّ تحديث مواد المعلم');
      await _refreshUsers();
    }
  }

  Future<void> _openParentChildren(UserSummary user) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _ParentChildrenDialog(parent: user),
    );
    if (result == true && mounted) {
      _snack('تمّ تحديث ربط الأبناء');
      await _refreshUsers();
    }
  }

  Future<void> _confirmDelete(UserSummary user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'حذف المستخدم',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          content: Text(
            'هل تريد حذف "${user.fullName}" نهائياً؟ لا يمكن التراجع.',
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                minimumSize: const Size(96, 44),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'حذف',
                style: TextStyle(fontFamily: 'Cairo', color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    final provider = context.read<AdminProvider>();
    final ok = await provider.deleteUser(user.userId);
    if (!mounted) return;
    _snack(ok ? 'تمّ الحذف' : (provider.error ?? 'فشل الحذف'));
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Cairo')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StaffWebShell(
        title: 'المستخدمون',
        subtitle: 'إدارة حسابات الطلاب والمعلمين وأولياء الأمور',
        roleLabel: 'مساحة المشرف',
        currentRoute: AppRoutes.adminManageUsers,
        items: adminShellItems(context),
        actions: [
          IconButton(
            tooltip: 'تحديث المستخدمين',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshUsers,
          ),
        ],
        child: Consumer<AdminProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.users == null) {
              return const LoadingState();
            }

            if (provider.error != null && provider.users == null) {
              return ErrorState(
                message: provider.error!,
                onRetry: _refreshUsers,
              );
            }

            final users = provider.users ?? const <UserSummary>[];
            final filtered = _filteredUsers(users);

            return RefreshIndicator(
              onRefresh: _refreshUsers,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppTheme.space6),
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1320),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _SectionHeading(
                            title: 'إحصائيات المستخدمين',
                            subtitle:
                                'ملخص سريع مبني على قائمة المستخدمين الحالية.',
                          ),
                          const SizedBox(height: AppTheme.space4),
                          _UserStatsGrid(users: users),
                          const SizedBox(height: AppTheme.space8),
                          _CreateUserPanel(onCreate: _openCreateForm),
                          const SizedBox(height: AppTheme.space8),
                          const _SectionHeading(
                            title: 'جدول المستخدمين',
                            subtitle: 'ابحث وصفّ الحسابات المحملة من الخادم.',
                          ),
                          const SizedBox(height: AppTheme.space4),
                          _FilterBar(
                            searchController: _searchController,
                            roleFilter: _roleFilter,
                            onQueryChanged: (_) => setState(() {}),
                            onRoleChanged: (role) {
                              setState(() => _roleFilter = role);
                            },
                          ),
                          const SizedBox(height: AppTheme.space4),
                          _UsersTablePanel(
                            users: filtered,
                            totalUsers: users.length,
                            // Client-side count from the already-loaded list:
                            // students carry parentId in their summaries.
                            parentChildrenCounts: {
                              for (final parent in users.where(
                                (u) => u.role == 'PARENT',
                              ))
                                parent.userId: users
                                    .where(
                                      (u) =>
                                          u.role == 'STUDENT' &&
                                          u.parentId == parent.userId,
                                    )
                                    .length,
                            },
                            onEdit: _openEditForm,
                            onDelete: _confirmDelete,
                            onManageAssignments: _openTeacherAssignments,
                            onManageChildren: _openParentChildren,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<UserSummary> _filteredUsers(List<UserSummary> users) {
    final query = _searchController.text.trim().toLowerCase();
    return users
        .where((user) {
          final roleMatches = _roleFilter == 'ALL' || user.role == _roleFilter;
          if (!roleMatches) return false;
          if (query.isEmpty) return true;
          final haystack = [
            user.fullName,
            user.email,
            user.phone,
            _roleLabel(user.role),
            user.department,
          ].whereType<String>().join(' ').toLowerCase();
          return haystack.contains(query);
        })
        .toList(growable: false);
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../models/admin_stats.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/staff_metric_card.dart';
import '../../widgets/staff_web_shell.dart';
import 'admin_shell_navigation.dart';

part 'admin_dashboard/data_quality_section.dart';
part 'admin_dashboard/formatting.dart';
part 'admin_dashboard/insight_panels.dart';
part 'admin_dashboard/recent_users_section.dart';
part 'admin_dashboard/shared_widgets.dart';
part 'admin_dashboard/summary_section.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _load(context.read<AdminProvider>());
    });
  }

  Future<void> _load(AdminProvider provider) async {
    await provider.loadStats();
    if (provider.stats == null) return;
    await provider.loadUsers();
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    await auth.logout();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StaffWebShell(
        title: 'لوحة التحكم',
        subtitle: 'نظرة شاملة على المستخدمين والمحتوى من بيانات الخادم',
        roleLabel: 'مساحة المشرف',
        currentRoute: AppRoutes.adminDashboard,
        items: adminShellItems(context),
        actions: [
          IconButton(
            tooltip: 'تحديث البيانات',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(context.read<AdminProvider>()),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
        child: Consumer<AdminProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.stats == null) {
              return const LoadingState();
            }

            if (provider.error != null && provider.stats == null) {
              return ErrorState(
                message: provider.error!,
                onRetry: () => _load(provider),
              );
            }

            final stats = provider.stats;
            if (stats == null) {
              return ErrorState(
                message: 'لا توجد بيانات لوحة التحكم حالياً.',
                onRetry: () => _load(provider),
              );
            }

            return RefreshIndicator(
              onRefresh: () => _load(provider),
              child: _AdminDashboardContent(
                stats: stats,
                users: provider.users,
                isLoadingUsers: provider.isLoading && provider.users == null,
                usersError: provider.users == null ? provider.error : null,
                onRefresh: () => _load(provider),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AdminDashboardContent extends StatelessWidget {
  const _AdminDashboardContent({
    required this.stats,
    required this.users,
    required this.isLoadingUsers,
    required this.usersError,
    required this.onRefresh,
  });

  final AdminStats stats;
  final List<UserSummary>? users;
  final bool isLoadingUsers;
  final String? usersError;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final totalUsers =
        stats.totalStudents +
        stats.totalTeachers +
        stats.totalParents +
        stats.totalAdmins;
    final activeUsers = users?.where((user) => user.isActive).length;
    final inactiveUsers = users == null ? null : users!.length - activeUsers!;
    final quality = _DataQualitySummary.fromUsers(users);

    return ListView(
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
                _DashboardSummaryBand(
                  totalUsers: totalUsers,
                  activeUsers: activeUsers,
                  activeStudentsThisWeek: stats.activeStudentsThisWeek,
                ),
                const SizedBox(height: AppTheme.space6),
                const _SectionHeading(
                  title: 'مؤشرات المنصة',
                  subtitle:
                      'الأرقام الحالية كما وصلت من لوحة المشرف في الخادم.',
                ),
                const SizedBox(height: AppTheme.space4),
                _MetricsGrid(cards: _metricCards(context, stats, totalUsers)),
                const SizedBox(height: AppTheme.space5),
                const _SectionHeading(
                  title: 'جودة البيانات',
                  subtitle: 'تنبيهات مشتقة من قائمة المستخدمين المحملة فقط.',
                ),
                const SizedBox(height: AppTheme.space4),
                _DataQualityGrid(
                  summary: quality,
                  onOpenUsers: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.adminManageUsers),
                ),
                const SizedBox(height: AppTheme.space5),
                _DashboardColumns(
                  primary: _RecentUsersPanel(
                    users: users,
                    isLoading: isLoadingUsers,
                    error: usersError,
                    onRetry: onRefresh,
                  ),
                  insights: [
                    _RoleDistributionPanel(
                      stats: stats,
                      totalUsers: totalUsers,
                    ),
                    _AccountStatusPanel(
                      totalUsers: totalUsers,
                      activeUsers: activeUsers,
                      inactiveUsers: inactiveUsers,
                    ),
                    _ContentSnapshotPanel(stats: stats),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _metricCards(
    BuildContext context,
    AdminStats stats,
    int totalUsers,
  ) {
    void openUsers() =>
        Navigator.of(context).pushNamed(AppRoutes.adminManageUsers);

    return [
      StaffMetricCard(
        title: 'إجمالي المستخدمين',
        value: '$totalUsers',
        subtitle: 'كل الحسابات المسجلة',
        icon: Icons.groups_rounded,
        color: AppTheme.primaryBlue,
        onTap: openUsers,
      ),
      StaffMetricCard(
        title: 'الطلاب',
        value: '${stats.totalStudents}',
        subtitle: 'حسابات الطلاب',
        icon: Icons.person_rounded,
        color: AppTheme.primaryGreen,
        onTap: openUsers,
      ),
      StaffMetricCard(
        title: 'المعلمون',
        value: '${stats.totalTeachers}',
        subtitle: 'حسابات المعلمين',
        icon: Icons.school_rounded,
        color: AppTheme.primaryTerracotta,
        onTap: openUsers,
      ),
      StaffMetricCard(
        title: 'أولياء الأمور',
        value: '${stats.totalParents}',
        subtitle: 'حسابات العائلات',
        icon: Icons.family_restroom_rounded,
        color: AppTheme.primaryOrange,
        onTap: openUsers,
      ),
      StaffMetricCard(
        title: 'المشرفون',
        value: '${stats.totalAdmins}',
        subtitle: 'حسابات الإدارة',
        icon: Icons.admin_panel_settings_rounded,
        color: AppTheme.primaryPurple,
        onTap: openUsers,
      ),
      StaffMetricCard(
        title: 'المواد',
        value: '${stats.totalSubjects}',
        subtitle: 'المواد المتاحة',
        icon: Icons.menu_book_rounded,
        color: AppTheme.primaryBlueDeep,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.adminQuestionBank),
      ),
      StaffMetricCard(
        title: 'الدروس',
        value: '${stats.totalLessons}',
        subtitle: 'الدروس المنشورة',
        icon: Icons.library_books_rounded,
        color: AppTheme.primaryGreenDeep,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.adminQuestionBank),
      ),
      // «محاولات الاختبار» و«دروس مكتملة» تبقيان غير قابلتين للنقر:
      // لا توجد صفحة أدمن آمنة لعرض المحاولات أو الإنجازات حالياً.
      StaffMetricCard(
        title: 'محاولات الاختبار',
        value: '${stats.totalAttempts}',
        subtitle: 'محاولات مكتملة',
        icon: Icons.assignment_turned_in_rounded,
        color: AppTheme.primaryYellowDeep,
      ),
      StaffMetricCard(
        title: 'دروس مكتملة',
        value: '${stats.totalCompletedLessons}',
        subtitle: 'إنجازات الطلاب',
        icon: Icons.check_circle_rounded,
        color: AppTheme.primaryRed,
      ),
    ];
  }
}

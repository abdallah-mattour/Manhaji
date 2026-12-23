import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/route_args.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../models/parent_dashboard.dart';
import '../../providers/parent_provider.dart';
import '../../widgets/account_profile_actions.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/vibrant_background.dart';

part 'parent_dashboard/activity_sections.dart';
part 'parent_dashboard/analytics_summary.dart';
part 'parent_dashboard/child_overview_card.dart';
part 'parent_dashboard/formatting.dart';
part 'parent_dashboard/shared_widgets.dart';

class ParentDashboardScreen extends StatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ParentProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة ولي الأمر'),
          backgroundColor: AppTheme.backgroundLight,
          elevation: 0,
          actions: [
            IconButton(
              tooltip: 'الإعدادات',
              icon: const Icon(Icons.settings_rounded),
              onPressed: () {
                Navigator.of(context).pushNamed(AppRoutes.parentSettings);
              },
            ),
          ],
        ),
        body: VibrantBackground(
          backgroundColor: AppTheme.backgroundLight,
          pattern: BackgroundPattern.none,
          child: Consumer<ParentProvider>(
            builder: (context, provider, _) {
              if (provider.isDashboardLoading && provider.dashboard == null) {
                return const LoadingState();
              }
              if (provider.dashboardError != null &&
                  provider.dashboard == null) {
                return ErrorState(
                  message: provider.dashboardError!,
                  onRetry: provider.loadDashboard,
                );
              }

              final dash = provider.dashboard;
              if (dash == null) return const SizedBox.shrink();

              return RefreshIndicator(
                onRefresh: () => provider.loadDashboard(),
                child: _ParentDashboardContent(
                  dashboard: dash,
                  onOpenChild: (studentId) => Navigator.pushNamed(
                    context,
                    AppRoutes.childProgress,
                    arguments: ChildProgressArgs(studentId),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ParentDashboardContent extends StatelessWidget {
  final ParentDashboard dashboard;
  final ValueChanged<int> onOpenChild;

  const _ParentDashboardContent({
    required this.dashboard,
    required this.onOpenChild,
  });

  @override
  Widget build(BuildContext context) {
    final children = dashboard.children;
    final summary = _AnalyticsSummary.fromDashboard(dashboard);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        _DashboardHeader(parentName: dashboard.fullName),
        const SizedBox(height: 20),
        if (children.isEmpty)
          const _EmptyChildrenCard()
        else ...[
          for (final child in children)
            _ChildOverviewCard(
              child: child,
              hasAttention: dashboard.alerts.any(
                (a) => a.studentId == child.studentId,
              ),
              onDetails: () => onOpenChild(child.studentId),
            ),
          const SizedBox(height: 8),
          const _SectionTitle(
            title: 'لمحة تحليلية',
            subtitle: 'ملخص عام مبني على بيانات الأطفال المرتبطين بحسابك',
          ),
          const SizedBox(height: 10),
          _AnalyticsSummaryGrid(summary: summary),
          const SizedBox(height: 22),
          // Phase 6A: the previous "أطفال يحتاجون متابعة" and
          // "الإشعارات والتنبيهات" sections showed the same backend alerts
          // twice — merged into one follow-up section below.
          const _SectionTitle(
            title: 'متابعة وتنبيهات',
            subtitle: 'تنبيهات مبنية على نشاط الأطفال ونتائجهم',
          ),
          const SizedBox(height: 10),
          _FollowUpSection(alerts: dashboard.alerts),
          const SizedBox(height: 22),
          const _SectionTitle(title: 'نتائج الاختبارات الأخيرة'),
          const SizedBox(height: 10),
          _RecentActivitySection(
            activities: dashboard.recentActivityAcrossChildren,
          ),
          const SizedBox(height: 22),
          const _SectionTitle(
            title: 'اقتراحات مبنية على البيانات',
            subtitle: 'مؤشرات مساعدة وليست حكمًا نهائيًا',
          ),
          const SizedBox(height: 10),
          _HomeRecommendations(recommendations: dashboard.recommendations),
        ],
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String parentName;

  const _DashboardHeader({required this.parentName});

  @override
  Widget build(BuildContext context) {
    final displayName = parentName.trim().isEmpty ? 'ولي الأمر' : parentName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'لوحة ولي الأمر',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'مرحباً، $displayName',
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryGreen,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'تابع تقدم طفلك الدراسي بسهولة',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textGray,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/route_args.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../models/teacher_dashboard.dart';
import '../../models/teacher_mistake_analytics.dart';
import '../../models/teacher_quiz.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/staff_metric_card.dart';
import '../../widgets/staff_web_shell.dart';
import 'teacher_shell_navigation.dart';

part 'teacher_dashboard/overview_section.dart';
part 'teacher_dashboard/quiz_and_mistake_cards.dart';
part 'teacher_dashboard/shared_widgets.dart';
part 'teacher_dashboard/student_cards.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _load(context.read<TeacherProvider>());
    });
  }

  Future<void> _load(TeacherProvider provider) async {
    await Future.wait([
      provider.loadDashboard(),
      provider.loadStudents(),
      provider.loadMistakeAnalytics(limit: 5),
      provider.loadTeacherQuizzes(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StaffWebShell(
        title: 'لوحة المعلم',
        subtitle: 'نظرة مباشرة على أداء الصف من بيانات الخادم',
        roleLabel: 'مساحة المعلم',
        currentRoute: AppRoutes.teacherDashboard,
        items: teacherShellItems(context),
        child: Consumer<TeacherProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.dashboard == null) {
              return const LoadingState();
            }
            if (provider.error != null && provider.dashboard == null) {
              return ErrorState(
                message: provider.error!,
                onRetry: () => _load(provider),
              );
            }
            final dash = provider.dashboard;
            if (dash == null) return const SizedBox.shrink();

            return RefreshIndicator(
              onRefresh: () => _load(provider),
              child: _TeacherDashboardContent(
                dashboard: dash,
                students: provider.students,
                mistakeAnalytics: provider.mistakeAnalytics,
                isMistakeAnalyticsLoading: provider.isMistakeAnalyticsLoading,
                mistakeAnalyticsError: provider.mistakeAnalyticsError,
                teacherQuizzes: provider.teacherQuizzes,
                isTeacherQuizzesLoading: provider.isTeacherQuizzesLoading,
                teacherQuizzesError: provider.teacherQuizzesError,
                onOpenStudents: () =>
                    Navigator.pushNamed(context, AppRoutes.classStudents),
                onOpenMistakes: () =>
                    Navigator.pushNamed(context, AppRoutes.teacherMistakes),
                onOpenQuizzes: () =>
                    Navigator.pushNamed(context, AppRoutes.teacherQuizzes),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TeacherDashboardContent extends StatelessWidget {
  const _TeacherDashboardContent({
    required this.dashboard,
    required this.students,
    required this.mistakeAnalytics,
    required this.isMistakeAnalyticsLoading,
    required this.mistakeAnalyticsError,
    required this.teacherQuizzes,
    required this.isTeacherQuizzesLoading,
    required this.teacherQuizzesError,
    required this.onOpenStudents,
    required this.onOpenMistakes,
    required this.onOpenQuizzes,
  });

  final TeacherDashboard dashboard;
  final List<ClassStudentSummary>? students;
  final TeacherMistakeAnalytics? mistakeAnalytics;
  final bool isMistakeAnalyticsLoading;
  final String? mistakeAnalyticsError;
  final List<TeacherQuizSummary>? teacherQuizzes;
  final bool isTeacherQuizzesLoading;
  final String? teacherQuizzesError;
  final VoidCallback onOpenStudents;
  final VoidCallback onOpenMistakes;
  final VoidCallback onOpenQuizzes;

  @override
  Widget build(BuildContext context) {
    final followUpStudents = (students ?? const <ClassStudentSummary>[])
        .where(
          (student) =>
              student.averageMastery < 60 || student.currentStreak == 0,
        )
        .toList(growable: false);
    final mistakes = mistakeAnalytics?.mistakes ?? const <TeacherMistakeRow>[];
    final publishedQuizzes = (teacherQuizzes ?? const <TeacherQuizSummary>[])
        .where((quiz) => quiz.isPublished)
        .toList(growable: false);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppTheme.space6),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TeacherHeader(dashboard: dashboard),
                const SizedBox(height: AppTheme.space5),
                _MetricsGrid(
                  dashboard: dashboard,
                  onOpenStudents: onOpenStudents,
                ),
                const SizedBox(height: AppTheme.space5),
                _TeacherInsightGrid(
                  followUpCount: followUpStudents.length,
                  mistakeCount: mistakes.length,
                  publishedQuizCount: publishedQuizzes.length,
                  onOpenStudents: onOpenStudents,
                  onOpenMistakes: onOpenMistakes,
                  onOpenQuizzes: onOpenQuizzes,
                ),
                const SizedBox(height: AppTheme.space5),
                _TeacherActionStrip(
                  onOpenMistakes: onOpenMistakes,
                  onOpenQuizzes: onOpenQuizzes,
                ),
                const SizedBox(height: AppTheme.space5),
                _ResponsivePair(
                  leading: _TopStudentsCard(
                    students: dashboard.topStudents,
                    onOpenAll: onOpenStudents,
                  ),
                  trailing: _ClassPulseCard(dashboard: dashboard),
                ),
                const SizedBox(height: AppTheme.space5),
                _ResponsivePair(
                  leading: _FollowUpStudentsCard(
                    students: followUpStudents,
                    onOpenAll: onOpenStudents,
                  ),
                  trailing: _PublishedQuizzesCard(
                    quizzes: publishedQuizzes,
                    isLoading: isTeacherQuizzesLoading,
                    error: teacherQuizzesError,
                    onOpenAll: onOpenQuizzes,
                  ),
                ),
                const SizedBox(height: AppTheme.space5),
                _RecentMistakesCard(
                  mistakes: mistakes,
                  isLoading: isMistakeAnalyticsLoading,
                  error: mistakeAnalyticsError,
                  onOpenAll: onOpenMistakes,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

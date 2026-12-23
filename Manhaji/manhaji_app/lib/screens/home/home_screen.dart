import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../config/api_config.dart';
import '../../models/student_assigned_quiz.dart';
import '../../models/student_assigned_quiz_alert.dart';
import '../../models/subject.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/student_assigned_quiz_provider.dart';
import '../../services/local_storage_service.dart';
import '../../services/quiz_service.dart';
import '../../utils/error_handler.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/mascot.dart';
import '../../widgets/student_assigned_quiz_alerts_section.dart';
import '../../widgets/student_assigned_quizzes_section.dart';
import '../../widgets/student_bottom_nav.dart';
import '../../widgets/vibrant_background.dart';
import '../learning/learning_screen.dart';
import '../subject/subject_lessons_screen.dart';

part 'widgets/challenge_section.dart';
part 'widgets/daily_goal_card.dart';
part 'widgets/rewards_cards.dart';
part 'widgets/subject_cards.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final lessonProvider = context.read<LessonProvider>();
    final assignedQuizProvider = context.read<StudentAssignedQuizProvider>();
    await Future.wait([
      lessonProvider.loadDashboard(),
      assignedQuizProvider.loadAssignedQuizzes(),
    ]);
    if (!mounted) return;
    if (lessonProvider.dashboard == null &&
        lessonProvider.errorMessage != null) {
      final storage = context.read<LocalStorageService>();
      if (!storage.isLoggedIn) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: VibrantBackground(
          child: Consumer<LessonProvider>(
            builder: (context, lessonProvider, _) {
              if (lessonProvider.isLoading &&
                  lessonProvider.dashboard == null) {
                return const LoadingState();
              }

              if (lessonProvider.errorMessage != null &&
                  lessonProvider.dashboard == null) {
                return ErrorState(
                  message: lessonProvider.errorMessage!,
                  onRetry: lessonProvider.loadDashboard,
                );
              }

              final dashboard = lessonProvider.dashboard;
              if (dashboard == null) {
                return ErrorState(
                  message: 'تعذّر تحميل البيانات',
                  onRetry: lessonProvider.loadDashboard,
                );
              }

              return SafeArea(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await Future.wait([
                      lessonProvider.loadDashboard(),
                      context
                          .read<StudentAssignedQuizProvider>()
                          .loadAssignedQuizzes(),
                    ]);
                  },
                  color: AppTheme.primaryTerracotta,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _buildHeader(
                          dashboard.fullName,
                          dashboard.totalPoints,
                          dashboard.currentStreak,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Consumer<StudentAssignedQuizProvider>(
                          builder: (context, assignedProvider, _) {
                            final hasQuizAlerts =
                                buildStudentAssignedQuizAlerts(
                                  assignedProvider.assignedQuizzes,
                                ).isNotEmpty;
                            return Column(
                              children: [
                                StudentAssignedQuizAlertsSection(
                                  quizzes: assignedProvider.assignedQuizzes,
                                  onAction: _startAssignedQuiz,
                                  maxVisibleAlerts: 2,
                                ),
                                StudentAssignedQuizzesSection(
                                  quizzes: assignedProvider.assignedQuizzes,
                                  isLoading: assignedProvider.isLoading,
                                  errorMessage: assignedProvider.errorMessage,
                                  onRetry: assignedProvider.loadAssignedQuizzes,
                                  onStart: _startAssignedQuiz,
                                  compact: hasQuizAlerts,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(child: _buildStatsRow()),
                      // Section header removed as it's now part of _buildStatsRow/Header style
                      if (dashboard.subjects.isEmpty)
                        // Defensive empty state — without this the user just
                        // sees a section header over blank space and assumes
                        // the app is broken. Most common cause: the student's
                        // grade has no Subject rows yet (DataSeeder didn't run
                        // for that grade's curriculum JSON). Tell the user
                        // what's wrong and what to do.
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppTheme.space5,
                              AppTheme.space6,
                              AppTheme.space5,
                              AppTheme.space8,
                            ),
                            child: _NoSubjectsCard(
                              gradeLevel: dashboard.gradeLevel,
                              onRetry: () => lessonProvider.loadDashboard(),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.space4,
                          ),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              // Post-screenshot fix v2 (2026-05-24): 0.85 still
                              // overflowed by 1.3px after the icon grew to 72px
                              // and title bumped to 18pt w900. 0.78 gives a
                              // comfortable ~10px of vertical headroom for the
                              // longest 2-line Arabic name ("التربية الإسلامية").
                              childAspectRatio: 0.78,
                            ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              return _SubjectCard(
                                subject: dashboard.subjects[index],
                                index: index,
                                onTap: () => _openSubject(
                                  dashboard.subjects[index],
                                  index,
                                ),
                              );
                            }, childCount: dashboard.subjects.length),
                          ),
                        ),
                      // "مكافآتي" — the student's rewards page (level, XP,
                      // streak, achievement badges). Separate from the shop
                      // below (which spends stars on cosmetics).
                      SliverToBoxAdapter(
                        child: _MyRewardsEntryCard(
                          onTap: () =>
                              Navigator.pushNamed(context, AppRoutes.rewards),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: _RewardsEntryCard(
                          points: dashboard.totalPoints,
                          streak: dashboard.currentStreak,
                          onTap: () => Navigator.pushNamed(
                              context, AppRoutes.rewardsShop),
                        ),
                      ),
                      // Daily-goal progress card — overall lessons completed vs
                      // total across all subjects, with a warm progress bar.
                      if (dashboard.subjects.isNotEmpty)
                        SliverToBoxAdapter(
                          child: _DailyGoalCard(
                            completed: dashboard.subjects.fold<int>(
                              0,
                              (sum, s) => sum + s.completedLessons,
                            ),
                            total: dashboard.subjects.fold<int>(
                              0,
                              (sum, s) => sum + s.totalLessons,
                            ),
                          ),
                        ),
                      // Knowledge Tracing "Challenge Me" — personalized adaptive
                      // quiz entry point. Only shown when the student has
                      // subjects to be challenged on.
                      if (dashboard.subjects.isNotEmpty)
                        SliverToBoxAdapter(
                          child: _ChallengeMeBanner(
                            onTap: () =>
                                _openChallengePicker(dashboard.subjects),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: const StudentBottomNav(currentIndex: 0),
      ),
    );
  }

  void _openSubject(Subject subject, int index) {
    // Same name-based dispatch as the card itself, so the subject screen's
    // app bar tints to the right colour regardless of API order.
    final slot = _SubjectColorRouter.indexForName(subject.name);
    final color = AppTheme.subjectColors[slot];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectLessonsScreen(
          subjectId: subject.id,
          subjectName: subject.name,
          subjectColor: color,
        ),
      ),
    );
  }

  /// "Challenge Me": pick a subject, then generate a personalized adaptive
  /// quiz for it. Scope is one subject at a time (per the project proposal),
  /// so we present a simple subject chooser bottom sheet.
  void _openChallengePicker(List<Subject> subjects) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => _ChallengeSubjectPicker(
        subjects: subjects,
        onPick: (subject) {
          Navigator.pop(sheetCtx);
          _startChallenge(subject);
        },
      ),
    );
  }

  /// Generate the personalized quiz for [subject] then push the quiz UI.
  /// Shows a brief loading dialog while the backend's BKT selector runs.
  Future<void> _startChallenge(Subject subject) async {
    final quizService = context.read<QuizApiService>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryTerracotta),
      ),
    );

    try {
      final quiz = await quizService.generatePersonalizedQuiz(subject.id);
      navigator.pop(); // dismiss loading dialog
      if (quiz.questions.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'لا توجد أسئلة كافية لهذا التحدّي بعد.',
              style: TextStyle(fontFamily: 'Cairo'),
            ),
          ),
        );
        return;
      }
      navigator.push(
        MaterialPageRoute(
          builder: (_) => LearningScreen(
            lessonId: -1, // unused in personalized mode
            lessonTitle: quiz.title,
            personalizedQuiz: quiz,
          ),
        ),
      );
    } catch (e) {
      navigator.pop(); // dismiss loading dialog
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            extractError(e),
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
    }
  }

  Future<void> _startAssignedQuiz(
    StudentAssignedQuizSummary assignedQuiz,
  ) async {
    final assignedProvider = context.read<StudentAssignedQuizProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final detail = await assignedProvider.loadAssignedQuizDetail(
      assignedQuiz.assignmentId,
    );
    if (!mounted) return;

    if (detail == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            assignedProvider.detailErrorMessage ?? 'تعذّر فتح الاختبار',
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return;
    }

    if (detail.questions.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'لا توجد أسئلة في هذا الاختبار بعد.',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      );
      return;
    }

    navigator.push(
      MaterialPageRoute(
        builder: (_) => LearningScreen(
          lessonId: -1,
          lessonTitle: detail.title,
          assignedQuiz: detail,
        ),
      ),
    );
  }

  /// Duolingo-style top bar with stats.
  Widget _buildHeader(String name, int points, int streak) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppTheme.cardWhite,
        border: Border(
          bottom: BorderSide(color: AppTheme.surfaceMuted, width: 2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Mascot Avatar (Left)
          GestureDetector(
            onTap: () => _showLogoutDialog(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.surfaceSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.surfaceMuted, width: 2),
              ),
              child: const ClipOval(
                child: Mascot(mood: MascotMood.idle, size: 36),
              ),
            ),
          ),

          // Stats Row (Center)
          Row(
            children: [
              _buildStatItem('🔥', '$streak', AppTheme.primaryOrange),
              const SizedBox(width: 16),
              _buildStatItem('⭐', '$points', AppTheme.primaryYellow),
            ],
          ),

          // Settings/Profile icon (Right)
          IconButton(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.settings),
            icon: const Icon(
              Icons.person_rounded,
              color: AppTheme.textGray,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value, Color color) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    // We moved stats to the header, so this can return a minimal sub-header
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        'موادي الدراسية',
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: AppTheme.textDark,
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppTheme.cardWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          title: const Text(
            'تسجيل الخروج',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppTheme.textDark,
            ),
          ),
          content: const Text(
            'هل تريد تسجيل الخروج؟',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              color: AppTheme.textDark,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: AppTheme.textGray,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.read<AuthProvider>().logout();
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                minimumSize: const Size(120, 48),
              ),
              child: const Text(
                'تسجيل الخروج',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../models/question_bank.dart';
import '../../models/teacher_dashboard.dart';
import '../../models/teacher_quiz.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/staff_web_shell.dart';
import 'teacher_shell_navigation.dart';

part 'teacher_quizzes/create_quiz_dialog.dart';
part 'teacher_quizzes/formatting.dart';
part 'teacher_quizzes/publish_quiz_dialog.dart';
part 'teacher_quizzes/question_picker.dart';
part 'teacher_quizzes/quiz_assignments_dialog.dart';
part 'teacher_quizzes/quiz_list.dart';
part 'teacher_quizzes/shared_widgets.dart';

class TeacherQuizzesScreen extends StatefulWidget {
  const TeacherQuizzesScreen({super.key});

  @override
  State<TeacherQuizzesScreen> createState() => _TeacherQuizzesScreenState();
}

class _TeacherQuizzesScreenState extends State<TeacherQuizzesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<TeacherProvider>();
      provider.loadTeacherQuizzes();
      if (provider.assignedSubjects == null) {
        provider.loadAssignedSubjects();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StaffWebShell(
        title: 'إدارة الاختبارات',
        subtitle: 'إنشاء اختبارات من بنك الأسئلة',
        roleLabel: 'مساحة المعلم',
        currentRoute: AppRoutes.teacherQuizzes,
        items: teacherShellItems(context),
        actions: [
          FilledButton.icon(
            onPressed: () => _openCreateDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إنشاء اختبار جديد'),
          ),
        ],
        child: Consumer<TeacherProvider>(
          builder: (context, provider, _) {
            if (provider.isTeacherQuizzesLoading &&
                provider.teacherQuizzes == null) {
              return const LoadingState();
            }
            if (provider.teacherQuizzesError != null &&
                provider.teacherQuizzes == null) {
              return ErrorState(
                message: provider.teacherQuizzesError!,
                onRetry: provider.loadTeacherQuizzes,
              );
            }

            return RefreshIndicator(
              onRefresh: () => provider.loadTeacherQuizzes(),
              child: _TeacherQuizzesContent(
                quizzes: provider.teacherQuizzes ?? const [],
                onCreate: () => _openCreateDialog(context),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openCreateDialog(BuildContext context) {
    final provider = context.read<TeacherProvider>();
    showDialog<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const _CreateTeacherQuizDialog(),
      ),
    );
  }
}

class _TeacherQuizzesContent extends StatelessWidget {
  const _TeacherQuizzesContent({required this.quizzes, required this.onCreate});

  final List<TeacherQuizSummary> quizzes;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppTheme.space6),
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _OverviewPanel(quizCount: quizzes.length, onCreate: onCreate),
                const SizedBox(height: AppTheme.space5),
                if (quizzes.isEmpty)
                  const _EmptyQuizzesPanel()
                else
                  _QuizGrid(quizzes: quizzes),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/route_args.dart';
import '../../app/theme.dart';
import '../../models/parent_dashboard.dart';
import '../../models/teacher_dashboard.dart';
import '../../providers/parent_provider.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/vibrant_background.dart';

part 'child_progress/formatting.dart';
part 'child_progress/progress_cards.dart';
part 'child_progress/quiz_performance.dart';
part 'child_progress/reports_section.dart';
part 'child_progress/shared_widgets.dart';

class ChildProgressScreen extends StatefulWidget {
  const ChildProgressScreen({super.key});

  @override
  State<ChildProgressScreen> createState() => _ChildProgressScreenState();
}

class _ChildProgressScreenState extends State<ChildProgressScreen> {
  bool _loaded = false;
  bool _invalidArgs = false;
  int? _studentId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is ChildProgressArgs) {
        _studentId = args.studentId;
        // Defer the load past the current build — loadChildDetail notifies
        // listeners synchronously (same pattern as StudentDetailScreen).
        final provider = context.read<ParentProvider>();
        Future.microtask(() {
          if (!mounted) return;
          provider.loadChildDetail(args.studentId);
        });
      } else {
        _invalidArgs = true;
      }
      _loaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_invalidArgs) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('تفاصيل الطفل')),
          body: ErrorState(
            message: 'لم يتم تحديد الطفل بشكل صحيح',
            onRetry: () => Navigator.of(context).pop(),
            retryLabel: 'رجوع',
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل الطفل'),
          leading: IconButton(
            tooltip: 'رجوع',
            icon: const Icon(Icons.arrow_forward_ios_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: VibrantBackground(
          backgroundColor: AppTheme.backgroundLight,
          pattern: BackgroundPattern.none,
          child: Consumer<ParentProvider>(
            builder: (context, provider, _) {
              if (provider.isChildDetailLoading &&
                  provider.childDetail == null) {
                return const LoadingState();
              }
              if (provider.childDetailError != null &&
                  provider.childDetail == null) {
                return ErrorState(
                  message: provider.childDetailError!,
                  onRetry: () => context.read<ParentProvider>().loadChildDetail(
                    _studentId!,
                  ),
                );
              }
              final student = provider.childDetail;
              if (student == null) return const SizedBox.shrink();

              return RefreshIndicator(
                onRefresh: () =>
                    context.read<ParentProvider>().loadChildDetail(_studentId!),
                child: _ChildDetailsContent(student: student),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChildDetailsContent extends StatelessWidget {
  final StudentDetail student;

  const _ChildDetailsContent({required this.student});

  @override
  Widget build(BuildContext context) {
    // Phase 6B: the page is grouped into 4 mobile sections. The previous
    // standalone "قائمة إنجاز الدروس" / "نقاط القوة" / "نقاط تحتاج مراجعة"
    // sections re-rendered the same subjectBreakdown data — their info now
    // lives inside each subject card (remaining lessons + strength/review
    // chips with the exact same thresholds: strength >= 75, review < 65).
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // ① ملخص الطفل
        const _SectionTitle(title: 'ملخص الطفل'),
        const SizedBox(height: 10),
        _ProfileSummaryCard(student: student),
        const SizedBox(height: 12),
        _OverallProgressCard(student: student),
        const SizedBox(height: 22),
        // ② المواد والتقدم
        const _SectionTitle(
          title: 'المواد والتقدم',
          subtitle: 'الإتقان والدروس المتبقية ونقاط القوة لكل مادة',
        ),
        const SizedBox(height: 10),
        if (student.subjectBreakdown.isEmpty)
          const _EmptyInfoCard(
            icon: Icons.bar_chart_rounded,
            title: 'لا توجد بيانات مواد حتى الآن',
            message: 'عند إكمال الدروس ستظهر نسب تقدم كل مادة هنا.',
          )
        else
          ...student.subjectBreakdown.map(
            (subject) => _SubjectProgressCard(subject: subject),
          ),
        const SizedBox(height: 22),
        // ③ النشاط
        const _SectionTitle(
          title: 'النشاط',
          subtitle: 'أداء الاختبارات الأخيرة',
        ),
        const SizedBox(height: 10),
        _QuizPerformanceSummary(student: student),
        const SizedBox(height: 22),
        // ④ اقتراحات المتابعة
        const _SectionTitle(
          title: 'اقتراحات مبنية على البيانات',
          subtitle: 'مؤشرات مساعدة وليست حكمًا نهائيًا',
        ),
        const SizedBox(height: 10),
        _ParentRecommendations(recommendations: student.recommendations),
        const SizedBox(height: 12),
        _ReportsSection(reports: student.reports),
      ],
    );
  }
}

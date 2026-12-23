part of '../child_progress_screen.dart';

class _ReportsSection extends StatelessWidget {
  final List<ParentReportSummary> reports;

  const _ReportsSection({required this.reports});

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const _EmptyInfoCard(
        icon: Icons.description_rounded,
        title: 'لا توجد تقارير بعد',
        message:
            'ستظهر هنا التقارير الذكية عند توليدها. يمكن للطالب توليد تقرير من شاشة التقارير.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < reports.length; i++) ...[
            _ReportTile(report: reports[i]),
            if (i != reports.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  final ParentReportSummary report;

  const _ReportTile({required this.report});

  @override
  Widget build(BuildContext context) {
    final riskColor = _riskColor(report.riskLevel);
    final riskLabel = _riskLabel(report.riskLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.description_rounded,
              color: AppTheme.primaryBlue,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _periodLabel(report.periodStart, report.periodEnd),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
            ),
            if (riskLabel != null)
              _StatusBadge(label: riskLabel, color: riskColor),
          ],
        ),
        if (report.summary != null && report.summary!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            report.summary!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textGray,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }

  String _periodLabel(String? start, String? end) {
    if (start == null && end == null) return 'تقرير دوري';
    return 'من $start إلى $end';
  }

  Color _riskColor(String? risk) {
    if (risk == 'HIGH') return AppTheme.primaryRed;
    if (risk == 'MEDIUM') return AppTheme.primaryOrange;
    return AppTheme.primaryGreen;
  }

  String? _riskLabel(String? risk) {
    if (risk == 'HIGH') return 'يحتاج متابعة';
    if (risk == 'MEDIUM') return 'متابعة متوسطة';
    if (risk == 'LOW') return 'وضع جيد';
    return null;
  }
}

class _ParentRecommendations extends StatelessWidget {
  final List<ParentRecommendation> recommendations;

  const _ParentRecommendations({required this.recommendations});

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const _EmptyInfoCard(
        icon: Icons.home_work_rounded,
        title: 'لا توجد اقتراحات حالياً',
        message:
            'طفلك يسير بشكل جيد! ستظهر مؤشرات مساعدة هنا عند الحاجة لمتابعة إضافية.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < recommendations.length; i++) ...[
            _RecommendationTile(recommendation: recommendations[i]),
            if (i != recommendations.length - 1) const Divider(height: 20),
          ],
        ],
      ),
    );
  }
}

class _RecommendationTile extends StatelessWidget {
  final ParentRecommendation recommendation;

  const _RecommendationTile({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final isHigh = recommendation.priority == 'HIGH';
    final color = isHigh ? AppTheme.primaryOrangeDeep : AppTheme.primaryGreen;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.home_work_rounded, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recommendation.title,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                recommendation.message,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textGray,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

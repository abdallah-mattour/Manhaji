part of '../admin_dashboard_screen.dart';

class _DataQualitySummary {
  const _DataQualitySummary({
    required this.isAvailable,
    this.parentsWithoutChildren,
    this.studentsWithoutParent,
    this.teachersWithoutMaterials,
  });

  final bool isAvailable;
  final int? parentsWithoutChildren;
  final int? studentsWithoutParent;
  final int? teachersWithoutMaterials;

  factory _DataQualitySummary.fromUsers(List<UserSummary>? users) {
    if (users == null) {
      return const _DataQualitySummary(isAvailable: false);
    }

    final parentIdsWithChildren = users
        .where((user) => user.role == 'STUDENT' && user.parentId != null)
        .map((user) => user.parentId!)
        .toSet();
    final parents = users.where((user) => user.role == 'PARENT');
    final students = users.where((user) => user.role == 'STUDENT');
    final teachers = users.where((user) => user.role == 'TEACHER');

    return _DataQualitySummary(
      isAvailable: true,
      parentsWithoutChildren: parents
          .where((parent) => !parentIdsWithChildren.contains(parent.userId))
          .length,
      studentsWithoutParent: students
          .where((student) => student.parentId == null)
          .length,
      teachersWithoutMaterials: teachers.where((teacher) {
        final department = teacher.department?.trim() ?? '';
        return teacher.assignedGrade == null && department.isEmpty;
      }).length,
    );
  }
}

class _DataQualityGrid extends StatelessWidget {
  const _DataQualityGrid({required this.summary, required this.onOpenUsers});

  final _DataQualitySummary summary;
  final VoidCallback onOpenUsers;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _DataQualityCard(
        key: const ValueKey('admin-quality-parents-without-children'),
        title: 'أولياء بلا أبناء',
        value: summary.parentsWithoutChildren,
        unavailable: !summary.isAvailable,
        icon: Icons.family_restroom_rounded,
        color: AppTheme.primaryOrange,
        onTap: onOpenUsers,
      ),
      _DataQualityCard(
        key: const ValueKey('admin-quality-students-without-parent'),
        title: 'طلاب بلا ولي أمر',
        value: summary.studentsWithoutParent,
        unavailable: !summary.isAvailable,
        icon: Icons.person_off_rounded,
        color: AppTheme.primaryRed,
        onTap: onOpenUsers,
      ),
      _DataQualityCard(
        key: const ValueKey('admin-quality-teachers-without-materials'),
        title: 'معلمون بلا مواد',
        value: summary.teachersWithoutMaterials,
        unavailable: !summary.isAvailable,
        icon: Icons.school_outlined,
        color: AppTheme.primaryBlue,
        onTap: onOpenUsers,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900
            ? 3
            : width >= 560
            ? 2
            : 1;
        const gap = AppTheme.space4;
        final itemWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }
}

class _DataQualityCard extends StatelessWidget {
  const _DataQualityCard({
    super.key,
    required this.title,
    required this.value,
    required this.unavailable,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final int? value;
  final bool unavailable;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusM),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.space5),
          decoration: _panelDecoration(),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: AppTheme.space3),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.space3),
              Text(
                unavailable ? 'غير متوفر' : '${value ?? 0}',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: unavailable ? 13 : 22,
                  fontWeight: FontWeight.w900,
                  color: unavailable ? AppTheme.textGray : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

part of '../manage_users_screen.dart';

class _UserStatsGrid extends StatelessWidget {
  const _UserStatsGrid({required this.users});

  final List<UserSummary> users;

  @override
  Widget build(BuildContext context) {
    final students = users.where((user) => user.role == 'STUDENT').length;
    final teachers = users.where((user) => user.role == 'TEACHER').length;
    final parents = users.where((user) => user.role == 'PARENT').length;
    final active = users.where((user) => user.isActive).length;

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppTheme.space4;
        final width = constraints.maxWidth;
        final columns = width >= 1120
            ? 4
            : width >= 760
            ? 2
            : 1;
        final itemWidth = (width - (gap * (columns - 1))) / columns;
        final cards = [
          StaffMetricCard(
            title: 'كل المستخدمين',
            value: '${users.length}',
            icon: Icons.groups_rounded,
            color: AppTheme.primaryBlue,
          ),
          StaffMetricCard(
            title: 'الطلاب',
            value: '$students',
            icon: Icons.person_rounded,
            color: AppTheme.primaryGreen,
          ),
          StaffMetricCard(
            title: 'المعلمون',
            value: '$teachers',
            icon: Icons.school_rounded,
            color: AppTheme.primaryTerracotta,
          ),
          StaffMetricCard(
            title: 'الحسابات النشطة',
            value: '$active',
            subtitle: 'أولياء الأمور: $parents',
            icon: Icons.verified_user_rounded,
            color: AppTheme.primaryPurple,
          ),
        ];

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

class _CreateUserPanel extends StatelessWidget {
  const _CreateUserPanel({required this.onCreate});

  final void Function(String role) onCreate;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'إنشاء مستخدم',
      subtitle: 'أضف حساباً جديداً باستخدام الحقول التي يدعمها الخادم.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = AppTheme.space3;
          final compact = constraints.maxWidth < 720;
          final itemWidth = compact
              ? constraints.maxWidth
              : (constraints.maxWidth - gap * 2) / 3;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              SizedBox(
                width: itemWidth,
                child: _CreateRoleButton(
                  label: 'إضافة طالب',
                  icon: Icons.person_add_alt_1_rounded,
                  color: AppTheme.primaryBlue,
                  onTap: () => onCreate('STUDENT'),
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: _CreateRoleButton(
                  label: 'إضافة معلم',
                  icon: Icons.school_rounded,
                  color: AppTheme.primaryGreen,
                  onTap: () => onCreate('TEACHER'),
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: _CreateRoleButton(
                  label: 'إضافة ولي أمر',
                  icon: Icons.family_restroom_rounded,
                  color: AppTheme.primaryOrange,
                  onTap: () => onCreate('PARENT'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CreateRoleButton extends StatelessWidget {
  const _CreateRoleButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(180, 52),
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.35)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
      ),
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.searchController,
    required this.roleFilter,
    required this.onQueryChanged,
    required this.onRoleChanged,
  });

  final TextEditingController searchController;
  final String roleFilter;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onRoleChanged;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: 'بحث وتصفية',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 740;
          final search = TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            style: const TextStyle(fontFamily: 'Cairo'),
            decoration: InputDecoration(
              labelText: 'ابحث بالاسم أو البريد أو الهاتف',
              labelStyle: const TextStyle(fontFamily: 'Cairo'),
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              filled: true,
              fillColor: AppTheme.cardWhite,
            ),
          );
          final chips = Wrap(
            spacing: AppTheme.space2,
            runSpacing: AppTheme.space2,
            children: [
              _RoleFilterChip(
                label: 'الكل',
                value: 'ALL',
                selectedValue: roleFilter,
                onSelected: onRoleChanged,
              ),
              _RoleFilterChip(
                label: 'الطلاب',
                value: 'STUDENT',
                selectedValue: roleFilter,
                onSelected: onRoleChanged,
              ),
              _RoleFilterChip(
                label: 'المعلمون',
                value: 'TEACHER',
                selectedValue: roleFilter,
                onSelected: onRoleChanged,
              ),
              _RoleFilterChip(
                label: 'أولياء الأمور',
                value: 'PARENT',
                selectedValue: roleFilter,
                onSelected: onRoleChanged,
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                search,
                const SizedBox(height: AppTheme.space3),
                chips,
              ],
            );
          }

          return Row(
            children: [
              Expanded(flex: 4, child: search),
              const SizedBox(width: AppTheme.space4),
              Expanded(flex: 5, child: chips),
            ],
          );
        },
      ),
    );
  }
}

class _RoleFilterChip extends StatelessWidget {
  const _RoleFilterChip({
    required this.label,
    required this.value,
    required this.selectedValue,
    required this.onSelected,
  });

  final String label;
  final String value;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final selected = value == selectedValue;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w800,
          color: selected ? Colors.white : AppTheme.textDark,
        ),
      ),
      selected: selected,
      selectedColor: AppTheme.primaryTerracotta,
      backgroundColor: AppTheme.surfaceSubtle,
      onSelected: (_) => onSelected(value),
    );
  }
}

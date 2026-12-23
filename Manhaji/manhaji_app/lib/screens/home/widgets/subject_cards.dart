part of '../home_screen.dart';

/// Shared subject-name → colour-slot dispatcher. Same heuristic as
/// `_SubjectCardState._colorIndexForSubject` — kept as a top-level helper so
/// `_HomeScreenState._openSubject` can use it without making the per-card
/// State public.
class _SubjectColorRouter {
  static int indexForName(String name) {
    final lower = name.toLowerCase();
    if (name.contains('الرياضيات') || lower.contains('math')) return 1;
    if (name.contains('الإسلامية') ||
        name.contains('الاسلامية') ||
        name.contains('التربية الإسلام') ||
        lower.contains('islam')) {
      return 2;
    }
    if (name.contains('الإنجليزية') || lower.contains('english')) return 3;
    return 0; // Arabic + unknown both fall to olive.
  }

  /// Subject icon by name — same semantic mapping as `_SubjectCard`'s
  /// instance helper, exposed statically so off-card widgets (the Challenge
  /// Me subject picker) can render the matching icon.
  static IconData iconForName(String name) {
    switch (indexForName(name)) {
      case 1:
        return Icons.calculate_rounded; // math
      case 2:
        return Icons.mosque_rounded; // islamic
      case 3:
        return Icons.language_rounded; // english
      default:
        return Icons.menu_book_rounded; // arabic + unknown
    }
  }
}

enum _SubjectKind { arabic, math, islamic, english, unknown }

/// Empty-state when the dashboard returns zero subjects for the student's
/// grade. Most common cause: the student is in a grade whose curriculum JSON
/// hasn't been seeded into MySQL yet — usually because the backend was
/// running before the Grade 2 (or 3, 4) JSON files landed and needs a
/// restart. Surface this clearly instead of silently rendering an empty
/// grid that looks like the app is broken.
class _NoSubjectsCard extends StatelessWidget {
  final int gradeLevel;
  final VoidCallback onRetry;

  const _NoSubjectsCard({required this.gradeLevel, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.space6),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        border: Border.all(
          color: AppTheme.warning.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: AppTheme.elevationLow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Mascot(mood: MascotMood.sad, size: 110)),
          const AppGap.v4(),
          Text(
            'لا توجد مواد للصف $gradeLevel بعد',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          const AppGap.v2(),
          const Text(
            'يبدو أن المنهج لهذا الصف لم يُحمَّل على الخادم. أعِد تشغيل الخادم لمزامنة المواد، ثم اسحب للأسفل للتحديث.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textGray,
              height: 1.6,
            ),
          ),
          const AppGap.v5(),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('تحديث'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subject grid card — large icon block, clear text, animated bar.
///
/// Pulled out as its own widget so the staggered entrance + tap-scale
/// doesn't bloat the parent build method. The decorative star sits
/// behind the icon with low alpha so it doesn't compete with the
/// subject name.
class _SubjectCard extends StatefulWidget {
  final Subject subject;
  final int index;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.subject,
    required this.index,
    required this.onTap,
  });

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  bool _pressed = false;

  /// Post-screenshot fix (2026-05-24): the previous index-based icon array
  /// assumed a specific subject order from the API and got scrambled when
  /// the actual order was different (English showed calculator, Math showed
  /// mosque, Islamic showed globe). Dispatch by subject name instead — works
  /// regardless of API ordering, and a brand-new subject just falls back to
  /// the default book icon instead of stealing some other subject's icon.
  ///
  /// The same fix applies to `_colorIndexForSubject` below — the
  /// AppTheme.subjectColors palette is meant to be semantically tied to the
  /// subject (Arabic=olive, Math=terracotta, Islamic=gold, English=teal),
  /// but index-by-position scrambled that whenever the API returned a
  /// different order.
  IconData _iconForSubject(String name) {
    final kind = _subjectKind(name);
    switch (kind) {
      case _SubjectKind.math:
        return Icons.calculate_rounded;
      case _SubjectKind.islamic:
        return Icons.mosque_rounded;
      case _SubjectKind.english:
        return Icons.language_rounded;
      case _SubjectKind.arabic:
      case _SubjectKind.unknown:
        return Icons.menu_book_rounded;
    }
  }

  /// Maps a subject to its slot in AppTheme.subjectColors / subjectLightColors
  /// (slot 0 = olive, 1 = terracotta, 2 = gold, 3 = teal). When the API
  /// returns subjects in a different order this keeps the semantic colour
  /// stable per subject. Unknown subjects fall back to olive.
  int _colorIndexForSubject(String name) {
    switch (_subjectKind(name)) {
      case _SubjectKind.arabic:
      case _SubjectKind.unknown:
        return 0; // olive — heritage
      case _SubjectKind.math:
        return 1; // terracotta — energy
      case _SubjectKind.islamic:
        return 2; // gold — sacred
      case _SubjectKind.english:
        return 3; // teal — international
    }
  }

  _SubjectKind _subjectKind(String name) {
    final lower = name.toLowerCase();
    if (name.contains('الرياضيات') || lower.contains('math')) {
      return _SubjectKind.math;
    }
    if (name.contains('الإسلامية') ||
        name.contains('الاسلامية') ||
        name.contains('التربية الإسلام') ||
        lower.contains('islam')) {
      return _SubjectKind.islamic;
    }
    if (name.contains('الإنجليزية') || lower.contains('english')) {
      return _SubjectKind.english;
    }
    if (name.contains('العربية') || lower.contains('arabic')) {
      return _SubjectKind.arabic;
    }
    return _SubjectKind.unknown;
  }

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _scale = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _entrance, curve: Curves.easeOutBack));
    _opacity = CurvedAnimation(parent: _entrance, curve: Curves.easeOut);
    // Stagger each card 80ms after the previous so the grid waves in.
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _entrance.forward();
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorSlot = _colorIndexForSubject(widget.subject.name);
    final color = AppTheme.subjectColors[colorSlot];
    final icon = _iconForSubject(widget.subject.name);

    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _pressed ? 0.96 : 1.0,
            duration: AppTheme.motionInstant,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.cardWhite,
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                border: Border.all(color: AppTheme.surfaceMuted, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.surfaceMuted,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.space4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Cover image when the backend provides one; otherwise a
                    // colored icon bubble (image-ready with graceful fallback).
                    Center(
                      child: _SubjectVisual(
                        coverImage: widget.subject.coverImage,
                        icon: icon,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Subject name — Flexible so the text always gets the
                    // available vertical space without pushing the progress
                    // bar past the card boundary. ellipsis on long names.
                    Flexible(
                      child: Text(
                        widget.subject.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                      child: LinearProgressIndicator(
                        value: widget.subject.progressPercent,
                        backgroundColor: AppTheme.surfaceSubtle,
                        valueColor: AlwaysStoppedAnimation(color),
                        minHeight: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Challenge Me" entry banner — the personalized adaptive-quiz call to action.
/// Visually distinct from the subject cards (purple gradient + bolt) so it
/// reads as a special action, not just another subject.
/// Subject card visual: a rounded cover image when the backend supplies one,
/// otherwise the colored icon bubble (our existing design as the fallback).
/// Makes the subject cards image-ready with no backend change required today.
class _SubjectVisual extends StatelessWidget {
  final String? coverImage;
  final IconData icon;
  final Color color;

  const _SubjectVisual({
    required this.coverImage,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final url = coverImage;
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: CachedNetworkImage(
          imageUrl: ApiConfig.resolveMediaUrl(url),
          width: 84,
          height: 84,
          fit: BoxFit.cover,
          placeholder: (context, url) => _bubble(),
          errorWidget: (context, url, error) => _bubble(),
        ),
      );
    }
    return _bubble();
  }

  Widget _bubble() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 3),
      ),
      child: Icon(icon, size: 36, color: color),
    );
  }
}

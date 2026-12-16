// lib/features/healing/presentation/screens/healing_pattern_awareness_screen.dart

import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/healing/data/models/healing_journey.dart';
import 'package:attune/features/quiz/domain/models/communication_style_result.dart';
import 'package:attune/features/quiz/domain/models/conflict_style_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/healing_providers.dart';

class HealingPatternAwarenessScreen extends ConsumerStatefulWidget {
  final HealingJourney journey;

  const HealingPatternAwarenessScreen({super.key, required this.journey});

  @override
  ConsumerState<HealingPatternAwarenessScreen> createState() =>
      _HealingPatternAwarenessScreenState();
}

class _HealingPatternAwarenessScreenState
    extends ConsumerState<HealingPatternAwarenessScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _profileData;
  Map<String, DateTime> _completionDates = const {};

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);

    try {
      final supabase = ref.read(supabaseClientProvider);
      final profile =
          await supabase
              .from('psych_profiles')
              .select('*')
              .eq('user_id', widget.journey.userId)
              .maybeSingle();

      if (profile != null) {
        final completedQuizzes =
            (profile['completed_quizzes'] as List?)
                ?.whereType<String>()
                .toList() ??
            const <String>[];
        final quizDates = await _loadQuizDates(completedQuizzes);
        setState(() {
          _profileData = profile;
          _completionDates = quizDates;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<Map<String, DateTime>> _loadQuizDates(List<String> quizTypes) async {
    if (quizTypes.isEmpty) {
      return const {};
    }

    final supabase = ref.read(supabaseClientProvider);
    final response = await supabase
        .from('quiz_responses')
        .select('quiz_type, completed_at')
        .eq('user_id', widget.journey.userId)
        .inFilter('quiz_type', quizTypes)
        .order('completed_at', ascending: false);

    final dates = <String, DateTime>{};
    for (final row in response) {
      final quizType = row['quiz_type'] as String?;
      final completedAt = row['completed_at'] as String?;
      if (quizType == null ||
          completedAt == null ||
          dates.containsKey(quizType)) {
        continue;
      }
      dates[quizType] = DateTime.parse(completedAt);
    }
    return dates;
  }

  Future<void> _completeStage() async {
    await ref.read(completePatternAwarenessProvider(widget.journey.id).future);
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  String _getAttachmentDisplay(AppLocalizations loc, dynamic attachment) {
    if (attachment == null) return loc.healing_notTakenYet;
    if (attachment is Map<String, dynamic>) {
      final primary = attachment['primary'];
      final secondary = attachment['secondary'];
      if (primary is String && secondary is String && secondary.isNotEmpty) {
        return loc.healing_styleWithTraits(
          _attachmentName(loc, primary),
          _attachmentName(loc, secondary),
        );
      }
      if (primary is String) {
        return loc.healing_styleTendency(_attachmentName(loc, primary));
      }
      return attachment['display_name'] ?? loc.healing_notTakenYet;
    }
    return loc.healing_notTakenYet;
  }

  String _getCommunicationDisplay(AppLocalizations loc, dynamic communication) {
    if (communication == null) return loc.healing_notTakenYet;
    if (communication is Map<String, dynamic>) {
      final primary =
          communication['primary_style'] ?? communication['primary'];
      if (primary is String) {
        return loc.healing_styleTendency(_communicationName(loc, primary));
      }
      return communication['display_name'] ?? loc.healing_notTakenYet;
    }
    return loc.healing_notTakenYet;
  }

  String _getConflictDisplay(AppLocalizations loc, dynamic conflict) {
    if (conflict == null) return loc.healing_notTakenYet;
    if (conflict is Map<String, dynamic>) {
      final primary = conflict['primary'];
      final secondary = conflict['secondary'];
      if (primary is String && secondary is String && secondary.isNotEmpty) {
        return loc.healing_styleWithSupport(
          _conflictName(loc, primary),
          _conflictName(loc, secondary),
        );
      }
      if (primary is String) {
        return loc.healing_styleTendency(_conflictName(loc, primary));
      }
      return conflict['display_name'] ?? loc.healing_notTakenYet;
    }
    return loc.healing_notTakenYet;
  }

  /// The quiz style names in the person's language; an unknown key reads
  /// as before (title case).
  String _attachmentName(AppLocalizations loc, String key) => switch (key) {
    'secure' => loc.quiz_spectrumSecure,
    'anxious' => loc.quiz_spectrumAnxious,
    'avoidant' => loc.quiz_spectrumAvoidant,
    'fearful' => loc.quiz_spectrumFearful,
    _ => _titleCase(key),
  };

  String _communicationName(AppLocalizations loc, String key) {
    final name = CommunicationStyleResult.displayNameOf(loc, key);
    return name == key ? _titleCase(key) : name;
  }

  String _conflictName(AppLocalizations loc, String key) {
    final name = ConflictStyleResult.displayNameOf(loc, key);
    return name == key ? _titleCase(key) : name;
  }

  String _titleCase(String value) {
    if (value.isEmpty) {
      return value;
    }

    return value
        .split(RegExp(r'[_\s-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  String? _formatCompletedAt(String quizType) {
    final value = _completionDates[quizType];
    if (value == null) {
      return null;
    }

    final local = value.toLocal();
    return DateFormat.yMMMd().format(local);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final loc = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final attachment = _profileData?['attachment_style'];
    final communication = _profileData?['communication_style'];
    final conflict = _profileData?['conflict_style'];

    return Scaffold(
      appBar: CircleAppBar(title: Text(loc.healing_stageTitlePatternAwareness),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.healing_stageOfFive(3),
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.md.h),
            Text(
              loc.healing_patternsHeading,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Gap(Spacing.sm.h),
            Text(
              loc.healing_patternsNote,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Gap(Spacing.xl.h),

            // Attachment style
            _buildPatternCard(
              label: loc.healing_attachmentStyle,
              value: _getAttachmentDisplay(loc, attachment),
              source:
                  attachment != null
                      ? MyDateFormat.join([
                        loc.healing_basedOnAttachmentQuiz,
                        _formatCompletedAt('attachment') ?? '',
                      ])
                      : loc.healing_completeAttachmentQuiz,
              colorScheme: colorScheme,
              textTheme: textTheme,
              isMissing: attachment == null,
            ),
            Gap(Spacing.md.h),

            // Communication style
            _buildPatternCard(
              label: loc.healing_communicationTendency,
              value: _getCommunicationDisplay(loc, communication),
              source:
                  communication != null
                      ? MyDateFormat.join([
                        loc.healing_basedOnCommunicationQuiz,
                        _formatCompletedAt('communication') ?? '',
                      ])
                      : loc.healing_completeCommunicationQuiz,
              colorScheme: colorScheme,
              textTheme: textTheme,
              isMissing: communication == null,
            ),
            Gap(Spacing.md.h),

            // Conflict style
            _buildPatternCard(
              label: loc.healing_conflictTendency,
              value: _getConflictDisplay(loc, conflict),
              source:
                  conflict != null
                      ? MyDateFormat.join([
                        loc.healing_basedOnConflictQuiz,
                        _formatCompletedAt('conflict') ?? '',
                      ])
                      : loc.healing_completeConflictQuiz,
              colorScheme: colorScheme,
              textTheme: textTheme,
              isMissing: conflict == null,
            ),

            const Spacer(),

            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: loc.healing_skipForNow,
                    onPressed: () => Navigator.pop(context),
                    size: ButtonSize.medium,
                    customColor: colorScheme.surfaceContainerHighest,
                    textColor: colorScheme.onSurface,
                  ),
                ),
                Gap(Spacing.md.w),
                Expanded(
                  child: AppButton(
                    label: loc.healing_continueArrow,
                    onPressed: _completeStage,
                    size: ButtonSize.medium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatternCard({
    required String label,
    required String value,
    required String source,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    bool isMissing = false,
  }) {
    return Container(
      padding: EdgeInsets.all(Spacing.md.w),
      decoration: BoxDecoration(
        color:
            isMissing
                ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                : colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
        border: Border.all(
          color:
              isMissing
                  ? colorScheme.outline.withValues(alpha: 0.1)
                  : colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color:
                  isMissing
                      ? colorScheme.onSurface.withValues(alpha: 0.5)
                      : colorScheme.primary,
            ),
          ),
          Gap(Spacing.xs.h),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color:
                  isMissing
                      ? colorScheme.onSurface.withValues(alpha: 0.5)
                      : null,
            ),
          ),
          Gap(Spacing.xs.h),
          Text(
            source,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

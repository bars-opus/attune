// lib/features/games/truth_or_dare/presentation/screens/custom_truth_or_dare_create_screen.dart
import 'package:attune/features/games/platform/feel/game_motion.dart';
import 'package:attune/features/games/truth_or_dare/domain/truth_or_dare_tones.dart';
import 'package:attune/features/games/truth_or_dare/presentation/providers/truth_or_dare_providers.dart';
import 'package:attune/features/games/truth_or_dare/presentation/widgets/truth_or_dare_game_ui.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomTruthOrDareCreateScreen extends ConsumerStatefulWidget {
  const CustomTruthOrDareCreateScreen({super.key});

  @override
  ConsumerState<CustomTruthOrDareCreateScreen> createState() =>
      _CustomTruthOrDareCreateScreenState();
}

class _CustomTruthOrDareCreateScreenState
    extends ConsumerState<CustomTruthOrDareCreateScreen> {
  final TextEditingController _contentController = TextEditingController();
  String _selectedType = 'truth';
  String _selectedTone = 'connecting';
  bool _isPrivate = true; // Private by default
  bool _isSubmitting = false;

  final List<String> _types = ['truth', 'dare'];

  String _typeDisplay(AppLocalizations l, String type) =>
      type == 'truth'
          ? l.games_truthOrDare_typeTruth
          : l.games_truthOrDare_typeDare;

  bool get _isValid =>
      _contentController.text.trim().isNotEmpty && !_isSubmitting;

  @override
  void initState() {
    super.initState();
    // Save question is worked out as the screen builds: without this it
    // was worked out once, with the field empty, and never enabled.
    _contentController.addListener(_draftChanged);
  }

  @override
  void dispose() {
    _contentController
      ..removeListener(_draftChanged)
      ..dispose();
    super.dispose();
  }

  void _draftChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _saveQuestion() async {
    if (!_isValid) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    // The provider keeps its answer, keyed by the question: dropped first,
    // so saving the same words again writes again.
    final create = createCustomTruthOrDareQuestionProvider((
      questionType: _selectedType,
      content: _contentController.text.trim(),
      tone: _selectedTone,
      isPrivate: _isPrivate,
    ));
    try {
      ref.invalidate(create);
      await ref.read(create.future);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.games_truthOrDare_questionSaved,
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.games_truthOrDare_questionNotSaved,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;

    return TruthOrDareScaffold(
      title: l.games_truthOrDare_writeQuestion,
      scrollable: true,
      bottom: TruthOrDarePrimaryAction(
        label: l.games_truthOrDare_saveQuestion,
        icon: Icons.check_rounded,
        busy: _isSubmitting,
        onPressed: _isValid ? _saveQuestion : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Type selector
          _SectionLabel(text: l.games_truthOrDare_sectionType),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in _types)
                _Choice(
                  label: _typeDisplay(l, type),
                  selected: _selectedType == type,
                  onSelected: () => setState(() => _selectedType = type),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Content
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            decoration: BoxDecoration(
              color: palette.panel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedType == 'truth'
                      ? l.games_truthOrDare_questionLabel
                      : l.games_truthOrDare_dareInstruction,
                  style: textTheme.labelLarge?.copyWith(
                    color: palette.mutedInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                // The cursor, selection and handles in the game's white:
                // left alone they follow the app's theme, green in a light
                // app.
                DefaultSelectionStyle(
                  cursorColor: palette.ink,
                  selectionColor: palette.ink.withValues(alpha: 0.32),
                  child: TextSelectionTheme(
                    data: TextSelectionThemeData(
                      cursorColor: palette.ink,
                      selectionColor: palette.ink.withValues(alpha: 0.32),
                      selectionHandleColor: palette.ink,
                    ),
                    child: TextField(
                      controller: _contentController,
                      maxLines: 4,
                      minLines: 2,
                      maxLength: 200,
                      textCapitalization: TextCapitalization.sentences,
                      style: textTheme.titleMedium?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            _selectedType == 'truth'
                                ? l.games_truthOrDare_hintTruth
                                : l.games_truthOrDare_hintDare,
                        hintMaxLines: 3,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.only(top: 8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tone selector
          _SectionLabel(text: l.games_truthOrDare_sectionTone),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tone in truthOrDareTones)
                _Choice(
                  label: '${tone.emoji} ${tone.label(l)}',
                  selected: _selectedTone == tone.id,
                  onSelected: () => setState(() => _selectedTone = tone.id),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Privacy setting
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            decoration: BoxDecoration(
              color: palette.panel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.line),
            ),
            child: Row(
              children: [
                Icon(
                  _isPrivate
                      ? Icons.lock_outline_rounded
                      : Icons.people_outline_rounded,
                  color: _isPrivate ? palette.mutedInk : palette.truth,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isPrivate
                            ? l.games_truthOrDare_private
                            : l.games_truthOrDare_sharedWithPartner,
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _isPrivate
                            ? l.games_truthOrDare_privateHint
                            : l.games_truthOrDare_sharedHint,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isPrivate,
                  onChanged: (value) => setState(() => _isPrivate = value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One choice in a row: the white pill when chosen, as the shell's tabs
/// are, and a dark panel otherwise.
///
/// Hand-built rather than a ChoiceChip: the chip's theme draws its
/// unselected label too faint to read on the red, and its fill out of
/// reach of the test that checks every word can be read where it sits.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = TruthOrDarePalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      container: true,
      excludeSemantics: true,
      onTap: onSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSelected,
        child: AnimatedContainer(
          duration: GameMotion.of(context, GameMotion.press),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? palette.ink : palette.panel,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? palette.ink : palette.line),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? palette.canvas : palette.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// A heading over a row of choices, in white: the first sits on the
/// game's red.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: TruthOrDarePalette.of(context).ink,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

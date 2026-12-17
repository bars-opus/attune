import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/games/platform/shell/game_settings_sheet.dart';
import 'package:attune/features/games/pool/domain/pool_strings.dart';
import 'package:attune/features/games/pool/presentation/state/pool_prefs.dart';
import 'package:attune/features/games/pool/presentation/widgets/pool_table_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pool's own tab in the games' settings sheet: Show the aim line and
/// Step controls, drawn as the General tab's switches are, each kept for
/// the phone.
class PoolSettings extends ConsumerWidget {
  const PoolSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final accent = PoolLook.theme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        GameSwitchCard(
          title: PoolStrings.aimLine(l),
          hint: PoolStrings.aimLineBody(l),
          value: ref.watch(poolAimLineProvider),
          accent: accent,
          onChanged: ref.read(poolAimLineProvider.notifier).set,
        ),
        const SizedBox(height: 12),
        GameSwitchCard(
          title: PoolStrings.stepControls(l),
          hint: PoolStrings.stepControlsBody(l),
          value: ref.watch(poolStepControlsProvider),
          accent: accent,
          onChanged: ref.read(poolStepControlsProvider.notifier).set,
        ),
      ],
    );
  }
}

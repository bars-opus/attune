import 'package:attune/core/widgets/circle_icon_button.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'dart:async';

import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/app/theme/app_theme.dart' show ColorSchemeExtension;
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/text/allow_large_text.dart';
import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'package:attune/features/auth/log_in/domain/phone_country.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_colors.dart';
import 'package:attune/features/auth/log_in/presentation/widgets/phone_country_picker_sheet.dart';
import 'package:attune/features/auth/sign_up/domain/country_names.dart';
import 'package:attune/features/safety/data/support_resources_repository.dart';
import 'package:attune/features/safety/presentation/providers/safety_providers.dart';
import 'package:attune/features/safety/presentation/providers/support_resources_providers.dart';
import 'package:attune/features/safety/presentation/screens/report_child_concern_screen.dart';
import 'package:attune/features/safety/presentation/screens/safety_pin_screen.dart';
import 'package:attune/features/safety/self_check/safety_self_check_row.dart';
import 'package:attune/features/settings/models/settings_config.dart';
import 'package:attune/home/home_seams.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:attune/core/widgets/card_inkwell.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/widgets/feedback/placeholder_card.dart';
import 'package:attune/core/widgets/info_row_widget.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// A narrower view of the screen, opened from another place: grief support
/// from Healing's "Someone I love died", help for young people from X1.
enum SupportFocus {
  grief(SupportCategory.grief),
  youth(SupportCategory.youth);

  const SupportFocus(this.category);

  final SupportCategory category;

  /// The route's `focus` query value; anything else is the whole screen.
  static SupportFocus? parse(String? value) {
    for (final f in values) {
      if (f.name == value) return f;
    }
    return null;
  }
}

/// Settings -> Support (Spec 1 §5.2, W7a): "Find support", signed in or
/// not, built by the Settings screen only while support_resources_v2 is on.
SettingsConfig supportResourcesSetting(BuildContext context) {
  final loc = AppLocalizations.of(context)!;
  return SettingsConfig(
    id: 'support_resources',
    title: loc.support_settingsTitle,
    subtitle: loc.support_settingsSubtitle,
    icon: Icons.support_outlined,
    type: SettingsItemType.navigation,
    routeName: RouteNames.safetyResources,
    onTap: () => context.push(RouteNames.safetyResources),
    // Grey: the Support section's colour (W7 ruling PF-L1).
    iconColor: Colors.grey,
    order: 0,
  );
}

/// The order categories are shown in, after emergency (Spec 1 §8 W7a).
const supportCategoryOrder = [
  SupportCategory.dv,
  SupportCategory.crisis,
  SupportCategory.sexualAssault,
  SupportCategory.sextortion,
  SupportCategory.childSafety,
  SupportCategory.youth,
  SupportCategory.lgbtqLegal,
  SupportCategory.grief,
  SupportCategory.perinatal,
  SupportCategory.addiction,
  SupportCategory.financialControl,
];

String supportCategoryLabel(AppLocalizations loc, SupportCategory c) =>
    switch (c) {
      SupportCategory.emergency => loc.support_categoryEmergency,
      SupportCategory.dv => loc.support_categoryDv,
      SupportCategory.crisis => loc.support_categoryCrisis,
      SupportCategory.sexualAssault => loc.support_categorySexualAssault,
      SupportCategory.sextortion => loc.support_categorySextortion,
      SupportCategory.childSafety => loc.support_categoryChildSafety,
      SupportCategory.youth => loc.support_categoryYouth,
      SupportCategory.lgbtqLegal => loc.support_categoryLgbtqLegal,
      SupportCategory.grief => loc.support_categoryGrief,
      SupportCategory.perinatal => loc.support_categoryPerinatal,
      SupportCategory.addiction => loc.support_categoryAddiction,
      SupportCategory.financialControl => loc.support_categoryFinancialControl,
    };

/// Support resources v2 (Spec 1 §8 W7a), shown by [SafetyResourcesScreen]
/// under support_resources_v2 (same route, so every link keeps working).
/// The country line and picker; emergency numbers first; each number and
/// link opened only after a confirmation that says what it may leave on the
/// phone; categories, with "Not the police" on help that isn't; the fallback
/// for a country without a checked list; the bundled catalogue offline.
/// Never animated (§2.2); quick exit in the bar and the app shell's gesture.
class SupportResourcesV2Screen extends ConsumerWidget {
  const SupportResourcesV2Screen({super.key, this.focus});

  final SupportFocus? focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final title = switch (focus) {
      SupportFocus.grief => loc.support_griefTitle,
      SupportFocus.youth => loc.support_youthTitle,
      null => loc.support_resourcesTitle,
    };
    final country = ref.watch(supportCountryProvider);
    return AllowLargeText(
      child: Scaffold(
        appBar: CircleAppBar(
          title: Text(title),
          actions: [
            CircleIconButton(
              icon: Icons.exit_to_app,
              tooltip: loc.support_quickExit,
              onPressed: () => ref.read(quickExitProvider).call(context),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(Spacing.lg),
            children: [
              if (focus == null) ...[
                const SafetyPinPromptCard(),
                // One card (owner 2026-12-02). Signed in, the report row
                // is always there, so the card is never empty; signed out,
                // neither row shows.
                if (ref.watch(homeAuthProvider).currentUser != null)
                  CardInkWell(
                    margin: EdgeInsets.zero,
                    enableFeedback: false,
                    // Settings' groups' height (owner 2026-12-02).
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.md,
                      vertical: Spacing.lg,
                    ),
                    child: const Column(
                      children: [
                        SafetySelfCheckRow(),
                        ReportChildConcernLink(showDivider: false),
                      ],
                    ),
                  ),
                // Room above the warning box (owner 2026-12-02).
                const SizedBox(height: Spacing.md),
                // The app's warning box (owner 2026-12-02), its words in
                // onSurface: the warning orange is too faint to read (§2.3).
                Builder(
                  builder: (context) {
                    final theme = Theme.of(context);
                    final scheme = theme.colorScheme;
                    return SemanticContainerWidget(
                      title: '',
                      content: '',
                      icon: Icons.warning_amber_rounded,
                      backgroundColor: scheme.warning.withValues(alpha: 0.1),
                      borderColor: scheme.warning,
                      iconColor: scheme.warning,
                      textTheme: theme.textTheme,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.support_resourcesIntro,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            loc.support_resourcesNoEmergencyService,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: Spacing.md),
              ],
              switch (country) {
                AsyncData(:final value) => _Directory(
                  country: value,
                  focus: focus,
                ),
                AsyncError() => _Directory(country: null, focus: focus),
                _ => const _Waiting(),
              },
              if (focus == null) ...[
                const SizedBox(height: Spacing.xl),
                const _QuickExitCard(),
                const SizedBox(height: Spacing.sm),
                const _QuickExitHow(),
              ],
              // A focused view has the bar's arrow (owner 2026-11-30): Back
              // only where there is no arrow (reached by go()).
              if (focus == null || !context.canPop()) ...[
              const SizedBox(height: Spacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  // onSurface, not the theme's green: 4.5:1 (§2.3).
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  // Reached by go() too (a notification, Healing): nothing
                  // to pop there, so home (sign-in's redirect takes a
                  // signed-out person to Welcome).
                  onPressed:
                      () =>
                          context.canPop()
                              ? context.pop()
                              : context.go(RouteNames.home),
                  // A focused view (grief, youth) says Back: never "not
                  // relevant" to someone who just lost a person (M-7).
                  child: Text(
                    focus == null ? loc.support_notNow : loc.support_back,
                  ),
                ),
              ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _countryName(AppLocalizations loc, String iso) => countryNameFor(
  iso,
  special: {'GB': loc.flow_countryUk, 'US': loc.flow_countryUs},
);

class _Directory extends ConsumerWidget {
  const _Directory({required this.country, required this.focus});

  final String? country;
  final SupportFocus? focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answer = ref.watch(supportResourcesProvider(country));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CountryLine(country: country),
        const SizedBox(height: Spacing.md),
        switch (answer) {
          AsyncData(:final value) => _Listing(answer: value, focus: focus),
          // A load that failed is not "no checked list": no sentence, only
          // the directory and the emergency line.
          AsyncError() => const _Unsupported(
            country: null,
            directoryUrl: supportDirectoryUrl,
          ),
          _ => const _Waiting(),
        },
      ],
    );
  }
}

class _CountryLine extends ConsumerWidget {
  const _CountryLine({required this.country});

  final String? country;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final current = country;
    final selected =
        current == null
            ? PhoneCountries.defaultCountry
            : PhoneCountries.all.firstWhere(
              (c) => c.isoCode == current,
              orElse: () => PhoneCountries.defaultCountry,
            );
    // Never animated (§2.2): showModalBottomSheet directly, not the shared
    // BottomSheetUtils (left as it is). The SizedBox bounds the picker's
    // Expanded list; the width rule is the shared helper's.
    final size = MediaQuery.sizeOf(context);
    final height = size.height * 0.9;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: AnimationStyle.noAnimation,
      constraints: BoxConstraints(
        maxHeight: height,
        maxWidth:
            size.shortestSide > Breakpoints.mobile
                ? ContentWidth.sheet
                : double.infinity,
      ),
      // The shell clamps every route, this sheet's too, to 1.0 (I-1).
      builder:
          (_) => AllowLargeText(
            child: DismissKeyboardOnTap(
              child: SizedBox(
                height: height,
                child: PhoneCountryPickerSheet(
                  selectedCountry: selected,
                  onCountrySelected:
                      (picked) =>
                          ref
                              .read(supportCountryOverrideProvider.notifier)
                              .state = picked.isoCode,
                ),
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final iso = country;
    final scheme = theme.colorScheme;
    final flag =
        iso == null
            ? null
            : PhoneCountries.all
                .where((c) => c.isoCode == iso)
                .map((c) => c.flag)
                .firstOrNull;
    // The app's info box (owner 2026-12-02): the country's flag, the line,
    // and Change in the app's green (its 4.5:1 shade, §2.3). At 2.0
    // "Choose a country" is wider than the line's half: the button wraps
    // within half the width instead of overflowing (I-1).
    return SemanticContainerWidget(
      title: '',
      content: '',
      icon: Icons.public_rounded,
      leading:
          flag == null
              ? null
              : ExcludeSemantics(
                child: Text(flag, style: const TextStyle(fontSize: 24)),
              ),
      backgroundColor: scheme.info.withValues(alpha: 0.1),
      borderColor: scheme.info,
      iconColor: scheme.info,
      textTheme: theme.textTheme,
      child: LayoutBuilder(
        builder:
            (context, constraints) => Row(
              children: [
                Expanded(
                  child: Text(
                    iso == null
                        ? loc.support_chooseCountry
                        : loc.support_helpFor(_countryName(loc, iso)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth / 2,
                  ),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: flowAccent(context),
                      textStyle: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onPressed: () => _choose(context, ref),
                    child: Text(
                      iso == null
                          ? loc.support_chooseCountryButton
                          : loc.support_changeCountry,
                      textAlign: TextAlign.center,
                      semanticsLabel:
                          iso == null
                              ? loc.support_chooseCountryButton
                              : loc.support_changeCountryLabel(
                                _countryName(loc, iso),
                              ),
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }
}

class _Listing extends ConsumerWidget {
  const _Listing({required this.answer, required this.focus});

  final SupportResources answer;
  final SupportFocus? focus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final signedIn = ref.watch(homeAuthProvider).currentUser != null;
    final focused = focus;
    final children = <Widget>[];

    void section(String heading, List<SupportResource> rows) {
      if (rows.isEmpty) return;
      children
        ..add(_Heading(heading))
        ..addAll([for (final r in rows) _ResourceCard(resource: r)]);
    }

    section(loc.support_emergencyHeading, answer.emergency);
    // A checked list without an emergency number still says what to do in
    // an emergency (the unsupported card says it for the rest).
    // Once: a focused view with no list of its own says it in its box.
    if (answer.emergency.isEmpty &&
        answer.countrySupported &&
        (focused == null || answer.inCategory(focused.category).isNotEmpty)) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm),
          child: Text(
            loc.support_localEmergency,
            // A size down (owner 2026-12-02).
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      );
    }
    if (!answer.countrySupported) {
      children.add(
        _Unsupported(
          country: answer.country,
          directoryUrl: answer.directoryUrl,
        ),
      );
    } else if (focused != null) {
      final rows = answer.inCategory(focused.category);
      if (rows.isEmpty) {
        children.add(
          _Unsupported(
            country: answer.country,
            directoryUrl: answer.directoryUrl,
            line: loc.support_noFocusList(
              _countryName(loc, answer.country ?? ''),
            ),
          ),
        );
      } else {
        section(supportCategoryLabel(loc, focused.category), rows);
      }
    } else {
      for (final c in supportCategoryOrder) {
        section(supportCategoryLabel(loc, c), answer.inCategory(c));
      }
      section(loc.support_anywhereHeading, answer.anywhere);
    }
    if (focused == SupportFocus.grief && signedIn) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: Spacing.lg),
          child: FilledButton.tonal(
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => context.push(RouteNames.reflectionJournal),
            child: Text(loc.support_writeInJournal),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md, bottom: Spacing.sm),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Asks before anything leaves the app, and says what it may leave behind:
/// the app's confirmation (owner 2026-12-02), at the phone's large text,
/// since it carries the privacy note (I-1).
Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) => ConfirmationDialog.show(
  context: context,
  type: ConfirmationType.info,
  title: title,
  message: body,
  confirmText: action,
  cancelText: AppLocalizations.of(context)!.support_cancel,
  allowLargeText: true,
);

Future<void> _openLink(
  BuildContext context,
  WidgetRef ref,
  String url, {
  String? site,
  String? body,
}) async {
  final loc = AppLocalizations.of(context)!;
  final name = site ?? Uri.tryParse(url)?.host ?? url;
  if (await _confirm(
        context,
        title: loc.support_linkConfirmTitle(name),
        body: body ?? loc.support_linkConfirmBody,
        action: loc.support_open,
      ) &&
      context.mounted) {
    await ref.read(supportLauncherProvider)(context, url);
  }
}

/// One resource as this screen shows it: the police tag, the hours, and
/// each way to reach it (the dial string; what each may leave behind on
/// the phone). Public for Spec 2's "Support for you" sheet (D5).
class SupportResourceCard extends StatelessWidget {
  const SupportResourceCard({super.key, required this.resource});

  final SupportResource resource;

  @override
  Widget build(BuildContext context) => _ResourceCard(resource: resource);
}

/// Opens [url] after this screen's own confirm ("It may show in your
/// browser history."). Public for Spec 2's "Support for you" sheet (D5).
Future<void> openSupportLinkConfirmed(
  BuildContext context,
  WidgetRef ref,
  String url,
) => _openLink(context, ref, url);

class _ResourceCard extends ConsumerWidget {
  const _ResourceCard({required this.resource});

  final SupportResource resource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final r = resource;
    final emergency = r.category == SupportCategory.emergency;
    final tag =
        r.isPolice
            ? loc.support_police
            : emergency
            ? null
            : loc.support_notPolice;

    Future<void> call(String number) async {
      if (await _confirm(
            context,
            title: loc.support_callConfirmTitle(number),
            body: loc.support_callConfirmBody,
            action: loc.support_callConfirmCall,
          ) &&
          context.mounted) {
        await ref.read(supportLauncherProvider)(
          context,
          'tel:${supportDialString(number)}',
        );
      }
    }

    Future<void> text(String number) async {
      if (await _confirm(
            context,
            title: loc.support_textConfirmTitle(number),
            body: loc.support_textConfirmBody,
            action: loc.support_open,
          ) &&
          context.mounted) {
        await ref.read(supportLauncherProvider)(
          context,
          'sms:${supportDialString(number)}',
        );
      }
    }

    final actions = <_Action>[
      if (r.phone case final phone?)
        _Action(
          icon: Icons.call_outlined,
          label: loc.support_call(phone),
          onPressed: () => call(phone),
        ),
      if (r.sms case final sms?)
        _Action(
          icon: Icons.sms_outlined,
          label: loc.support_text(sms),
          onPressed: () => text(sms),
        ),
      if (r.whatsapp case final whatsapp?)
        _Action(
          icon: Icons.chat_outlined,
          label: loc.support_whatsapp,
          onPressed:
              () => _openLink(
                context,
                ref,
                'https://wa.me/${supportDialString(whatsapp).replaceAll('+', '')}',
                // A chat stays in WhatsApp, not in a browser's history.
                site: loc.support_whatsapp,
                body: loc.support_whatsappConfirmBody,
              ),
        ),
      if (r.url case final url?)
        _Action(
          icon: Icons.open_in_new,
          label: loc.support_website,
          onPressed: () => _openLink(context, ref, url),
        ),
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: Spacing.sm),
      elevation: 0,
      color: scheme.surfaceContainerLow,
      // Emergency numbers stand out by a border, never by colour alone:
      // they also sit first, under their own heading.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md),
        side:
            emergency
                ? BorderSide(color: scheme.error, width: 2)
                : BorderSide.none,
      ),
      child: Padding(
        // Settings' groups' height (owner 2026-12-02).
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The name, and the police tag at the far end of its line
            // (owner 2026-12-02). The tag takes what it needs, up to 45% of
            // the line, and wraps at large text rather than pushing past
            // the card.
            LayoutBuilder(
              builder:
                  (context, box) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          r.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      if (tag != null) ...[
                        const SizedBox(width: Spacing.sm),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth * 0.45,
                          ),
                          child: _Tag(tag),
                        ),
                      ],
                    ],
                  ),
            ),
            if (r.description case final description?) ...[
              const SizedBox(height: Spacing.xs),
              Text(description, style: theme.textTheme.bodyMedium),
            ],
            if (r.hours case final hours?) ...[
              const SizedBox(height: Spacing.xs),
              Text(
                hours,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: Spacing.md),
            // Each way to reach it, one app row each (owner 2026-12-02).
            for (final (i, action) in actions.indexed)
              _Action(
                icon: action.icon,
                label: action.label,
                onPressed: action.onPressed,
                last: i == actions.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: 2,
        ),
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.last = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// The card's last: no line under it.
  final bool last;

  // The app's row (owner 2026-12-02), at least 48 dp with no subtitle.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: InfoRowWidget(
      title: label,
      subtitle: '',
      icon: icon,
      showDivider: !last,
      showTrailingArrow: true,
      onTap: onPressed,
    ),
  );
}

class _Unsupported extends ConsumerWidget {
  const _Unsupported({
    required this.country,
    required this.directoryUrl,
    this.line,
  });

  final String? country;
  final String directoryUrl;

  /// Replaces the "no checked list" sentence (a focused view).
  final String? line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final iso = country;
    final sentence =
        line ??
        (iso == null ? null : loc.support_unsupported(_countryName(loc, iso)));
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The app's warning box (owner 2026-11-30). Its words are drawn
        // here in onSurface: the warning orange is too faint to read (§2.3).
        SemanticContainerWidget(
          title: '',
          content: '',
          icon: Icons.warning_amber_rounded,
          backgroundColor: scheme.warning.withValues(alpha: 0.1),
          borderColor: scheme.warning,
          iconColor: scheme.warning,
          textTheme: theme.textTheme,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sentence != null) ...[
                Text(
                  sentence,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: Spacing.xs),
              ],
              Text(
                loc.support_localEmergency,
                // A size down (owner 2026-12-02).
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        // The app's row (owner 2026-12-02).
        CardInkWell(
          margin: EdgeInsets.zero,
          enableFeedback: false,
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.sm,
          ),
          // A 48 dp target with no subtitle under it.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: InfoRowWidget(
              title: loc.support_findHelpline,
              subtitle: '',
              icon: Icons.travel_explore_rounded,
              showDivider: false,
              showTrailingArrow: true,
              onTap: () => _openLink(context, ref, directoryUrl),
            ),
          ),
        ),
      ],
    );
  }
}

/// Nothing for the first 400 ms; then still placeholders in the shape of
/// the cards to come, no bar (owner 2026-12-02). Never moving (§2.2); a
/// screen reader hears "Loading" once.
class _Waiting extends StatefulWidget {
  const _Waiting();

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting> {
  bool _show = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox(height: 48);
    final loc = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      label: loc.support_loading,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [PlaceholderCard(), PlaceholderCard()],
      ),
    );
  }
}

class _QuickExitCard extends ConsumerWidget {
  const _QuickExitCard();

  static const _exitRed = Color(0xFFB3261E);
  static const _exitRedDark = Color(0xFFEF5350);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // The app's card and row (owner 2026-12-02). Marked out by red words
    // and a red icon, 4.5:1 or more on the card in both themes (M3's error
    // red in light, 6.5:1; a lighter red in dark).
    final exitRed =
        theme.brightness == Brightness.dark ? _exitRedDark : _exitRed;
    return CardInkWell(
      margin: EdgeInsets.zero,
      enableFeedback: false,
      // No outline, as the resource cards above it (owner 2026-12-02).
      borderColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm,
      ),
      child: InfoRowWidget(
        title: loc.support_exitNow,
        subtitle: loc.support_quickExitBody,
        icon: Icons.exit_to_app_rounded,
        titleFontColor: exitRed,
        iconColor: exitRed,
        // The icon in the middle of the card, not at its top.
        pinAvatar: false,
        backgroundColor: exitRed.withValues(alpha: 0.12),
        showDivider: false,
        showTrailingArrow: true,
        onTap: () => ref.read(quickExitProvider).call(context),
      ),
    );
  }
}

/// Under Exit now (owner 2026-12-02): what it does, read before it is
/// needed. Pressing it never asks first: a second tap would leave Attune on
/// screen. The app's info box, its words in onSurface (§2.3).
class _QuickExitHow extends StatelessWidget {
  const _QuickExitHow();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SemanticContainerWidget(
      title: '',
      content: '',
      icon: Icons.info_outline_rounded,
      backgroundColor: scheme.info.withValues(alpha: 0.1),
      borderColor: scheme.info,
      iconColor: scheme.info,
      textTheme: theme.textTheme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.support_quickExitHowTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            loc.support_quickExitHow,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

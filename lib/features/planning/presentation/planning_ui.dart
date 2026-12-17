import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/notes/note_date_sections.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:attune/app/theme/app_colors.dart';
import 'package:attune/core/widgets/feedback/export_extensions.dart';
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/widgets/feedback/confirmation_dialog.dart';
import 'package:attune/core/widgets/feedback/empty_state.dart';
import 'package:attune/core/widgets/feedback/error_state.dart';
import 'package:attune/app/theme/app_theme.dart';
import 'package:attune/core/utils/bottom_sheet_utils.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/widgets/cupertino_date_time_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:attune/app/routing/app_router.dart' show RouteNames;
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';

import '../data/planning_error.dart';
import '../data/planning_models.dart';
import '../domain/code_point_limit.dart';
import 'package:attune/features/subscriptions/presentation/premium_access.dart';

/// A new plan's currency: the phone's, else USD (the server wants three
/// capital letters).
String planningDeviceCurrency() {
  final code = NumberFormat.simpleCurrency().currencyName ?? '';
  return RegExp(r'^[A-Z]{3}$').hasMatch(code) ? code : 'USD';
}

/// Must equal `planning_v2_icons()` / `planning_v2_colors()` in migration
/// 20261012200100 (a test parses the SQL and compares).
const List<String> planningIconKeys = [
  'flag',
  'plane',
  'heart',
  'home',
  'cart',
  'sun',
  'star',
  'gift',
  'book',
  'dumbbell',
  'utensils',
  'baby',
  'ring',
  'box',
  'music',
  'paw',
  'note',
  'check',
  'family',
  'party',
  'cake',
];
const List<String> planningColorKeys = [
  'rose',
  'amber',
  'teal',
  'indigo',
  'green',
  'slate',
  'violet',
  'orange',
];

const Map<String, IconData> _icons = {
  'flag': Icons.flag_rounded,
  'plane': Icons.flight_rounded,
  'heart': Icons.favorite_rounded,
  'home': Icons.home_rounded,
  'cart': Icons.shopping_cart_rounded,
  'sun': Icons.wb_sunny_rounded,
  'star': Icons.star_rounded,
  'gift': Icons.card_giftcard_rounded,
  'book': Icons.menu_book_rounded,
  'dumbbell': Icons.fitness_center_rounded,
  'utensils': Icons.restaurant_rounded,
  'baby': Icons.child_friendly_rounded,
  'ring': Icons.diamond_rounded,
  'box': Icons.inventory_2_rounded,
  'music': Icons.music_note_rounded,
  'paw': Icons.pets_rounded,
  'note': Icons.sticky_note_2_rounded,
  'check': Icons.checklist_rounded,
  'family': Icons.family_restroom_rounded,
  'party': Icons.celebration_rounded,
  'cake': Icons.cake_rounded,
};

IconData planningIcon(String key) => _icons[key] ?? Icons.folder_rounded;

/// How a date night or a trip shows on the calendar and the couple map
/// (owner 2026-12-07): its category's starter icon and colour. Null for
/// other plans, which keep the plain calendar icon and no map pin.
({String icon, String color})? planningPlanMark(String? categoryKey) => switch (categoryKey) {
      'date_nights' => (icon: 'heart', color: 'violet'),
      'trips' => (icon: 'plane', color: 'teal'),
      _ => null,
    };

/// Category and rich-text colour tokens are seeded from the app's own
/// palette (lib/app/theme/app_colors.dart) — never free-standing hex — and
/// expanded per theme brightness, so Planning matches the app in light and dark.
const Map<String, Color> _seeds = {
  'green': LightColors.primary,
  'teal': LightColors.moderate,
  'violet': LightColors.luxury,
  'purple': LightColors.luxury,
  'amber': LightColors.ultraLuxury,
  'yellow': LightColors.ultraLuxury,
  'orange': LightColors.warning,
  'rose': LightColors.error,
  'pink': LightColors.error,
  'indigo': LightColors.info,
  'blue': LightColors.info,
  'slate': LightColors.grey,
};

final Map<(String, Brightness), ColorScheme> _schemes = {};

ColorScheme _scheme(String token, Brightness brightness) =>
    _schemes.putIfAbsent(
      (token, brightness),
      () => ColorScheme.fromSeed(
        seedColor: _seeds[token] ?? LightColors.grey,
        brightness: brightness,
      ),
    );

/// Tonal container + on-container pair for a category colour token.
({Color container, Color onContainer}) planningTone(
  BuildContext context,
  String token,
) {
  final s = _scheme(token, Theme.of(context).brightness);
  return (container: s.primaryContainer, onContainer: s.onPrimaryContainer);
}

/// The solid fill behind a category's icon, under an icon in the theme's
/// background colour. Used for the category rows, the gallery ideas and
/// the colour picker, so a new category looks the way it will on the list.
///
/// Dark mode: the colour's primary tone. Light mode: the app colour itself
/// (bright), deepened toward the primary tone only as far as the white
/// icon needs to stay readable (3:1) — so orange and amber deepen a
/// little, the rest stay as they are.
Color planningCategoryFill(BuildContext context, String token) {
  final theme = Theme.of(context);
  final deep = _scheme(token, theme.brightness).primary;
  if (theme.brightness == Brightness.dark) return deep;
  final icon = theme.colorScheme.background; // ignore: deprecated_member_use
  final seed = _seeds[token] ?? LightColors.grey;
  for (var t = 0.0; t <= 1.0; t += 0.05) {
    final c = Color.lerp(seed, deep, t)!;
    if (_contrast(c, icon) >= 3.0) return c;
  }
  return deep;
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

const _richTextTokens = ['yellow', 'green', 'blue', 'pink', 'purple'];

/// Rich-text highlight tokens (spec §6.1). Quill resolves `background`
/// through DefaultStyles.palette first, so tokens never become hex.
Map<String, Color> planningHighlightPalette(Brightness b) => {
  for (final t in _richTextTokens) t: _scheme(t, b).primaryContainer,
};

/// Text-colour tokens: the scheme's primary tone, readable in both themes.
Color planningTextTone(String token, Brightness b) => _scheme(token, b).primary;

const planningRouteName = 'planning_flow';

/// Title a new note starts with; replaced by the note's first line on its
/// first save (Notes category only).
// i18n-ignore: persisted as the note's saved title and compared against it.
const planningNewNoteTitle = 'New note';

/// Every Planning screen is pushed with this name so an `inactive` failure
/// can pop the whole Planning stack in one call (spec §9: fail closed and leave).
Route<T> planningRoute<T>(Widget page) => MaterialPageRoute<T>(
  builder: (_) => page,
  settings: const RouteSettings(name: planningRouteName),
);

/// A checklist item a partner changed first (a stale version): said calmly
/// wherever an item is edited (the plan's checklist, the To-dos rows).
String planningItemChangedMessage(BuildContext context) =>
    AppLocalizations.of(context)!.planning_uiItemChanged;

void showPlanningError(BuildContext context, Object error) {
  final e = mapPlanningError(error);
  // Subscriptions phase 3: a start that needs a plan opens the paywall.
  if (e is PlanningPremiumRequired) {
    showPremiumPaywall(context, e.need);
    return;
  }
  if (e is PlanningAccountNotReady) return _toOnboarding(context);
  context.showErrorSnackbar(
    planningErrorText(AppLocalizations.of(context)!, e),
  );
  if (e is PlanningUnauthorized) {
    Navigator.of(context).popUntil((r) => r.settings.name != planningRouteName);
  }
}

/// Entry gates fix round (review M-3): the account gate refused. Say what
/// to do, leave Planning and open the onboarding gate, which shows what the
/// account still owes (or sends a complete one home).
void _toOnboarding(BuildContext context) {
  final loc = AppLocalizations.of(context);
  context.showErrorSnackbar(
    loc?.flow_accountNotReady ??
        lookupAppLocalizations(const Locale('en')).flow_accountNotReady,
  );
  final router = GoRouter.maybeOf(context);
  Navigator.of(context).popUntil((r) => r.settings.name != planningRouteName);
  router?.go(RouteNames.onboarding);
}

/// The app's ConfirmationDialog, resolved by the dialog closing rather than
/// by its callbacks: `ConfirmationDialog.show` awaits a completer that a
/// barrier tap never completes, so a tap outside would hang the caller.
Future<bool> planningConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
  bool destructive = false,
}) async {
  return ConfirmationDialog.show(
    context: context,
    type:
        destructive ? ConfirmationType.destructive : ConfirmationType.info,
    title: title,
    message: message,
    confirmText: confirmText,
  );
}

/// A "used/max" counter in code points, for fields limited by
/// [CodePointLengthFormatter] (Flutter's built-in counter counts graphemes).
InputCounterWidgetBuilder codePointCounter(
  TextEditingController controller,
  int max,
) =>
    (context, {required currentLength, required isFocused, maxLength}) => Text(
      '${codePointLength(controller.text)}/$max',
      style: Theme.of(context).textTheme.bodySmall,
    );

/// The single Planning line on the Conversations card.
String planningSummaryLine(
  AppLocalizations l,
  PlanningSummary? summary,
) => switch (summary) {
  null => l.planning_uiSummaryStart,
  PlanningSummary(
    kind: PlanningSummaryKind.overdue,
    :final title,
    :final contextDate,
  ) =>
    contextDate == null
        ? l.planning_uiSummaryOverdue(title)
        : l.planning_uiSummaryOverdueOn(
          title,
          DateFormat.MMMd().format(contextDate),
        ),
  PlanningSummary(
    kind: PlanningSummaryKind.upcoming,
    :final title,
    :final contextDate,
  ) =>
    contextDate == null
        ? title
        : MyDateFormat.join([title, DateFormat.MMMd().format(contextDate)]),
  PlanningSummary(:final title) => title,
};

String formatPlanningRange(
  BuildContext context,
  DateTime? start,
  DateTime? end,
) {
  if (start == null) return AppLocalizations.of(context)!.planning_uiPickDate;
  final full = DateFormat.yMMMd();
  if (end == null || end == start) return full.format(start);
  if (start.year == end.year)
    return '${DateFormat.MMMd().format(start)} – ${DateFormat.MMMd().format(end)}, ${end.year}';
  return '${full.format(start)} – ${full.format(end)}';
}

/// The app's ErrorStateWidget with Planning's actionable copy (checklist
/// 5.1). An ended relationship offers Close, never Retry (spec §9).
class PlanningErrorState extends StatelessWidget {
  const PlanningErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final e = mapPlanningError(error);
    final closed = e is PlanningUnauthorized;
    final l = AppLocalizations.of(context)!;
    // Entry gates fix round (review M-3): the account gate refused.
    if (e is PlanningAccountNotReady) {
      return Center(
        child: ErrorStateWidget(
          type: ErrorStateType.permissionError,
          title: l.planning_uiCouldNotLoad,
          subtitle: l.flow_accountNotReady,
          primaryActionLabel: l.flow_accountNotReadyAction,
          onPrimaryAction: () => _toOnboarding(context),
        ),
      );
    }
    return Center(
      child: ErrorStateWidget(
        type: switch (e) {
          PlanningUnauthorized() => ErrorStateType.permissionError,
          PlanningNetwork() => ErrorStateType.networkError,
          _ => ErrorStateType.genericError,
        },
        title: closed ? l.planning_uiClosed : l.planning_uiCouldNotLoad,
        subtitle: planningErrorText(l, e),
        primaryActionLabel: closed ? l.flow_close : l.commonRetry,
        onPrimaryAction:
            closed ? () => Navigator.of(context).maybePop() : onRetry,
      ),
    );
  }
}

/// The app's EmptyStateWidget for Planning's empty lists.
class PlanningEmptyState extends StatelessWidget {
  const PlanningEmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.detail,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String message;

  /// A line under the message.
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => EmptyStateWidget(
    type: EmptyStateType.custom,
    icon: icon,
    title: message,
    subtitle: detail,
    actionLabel: actionLabel,
    onAction: onAction,
    compact: false,
  );
}

/// Not colour-only (spec §5): carries its own semantics node.
class PlanningNewDot extends StatelessWidget {
  const PlanningNewDot({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: AppLocalizations.of(context)!.planning_uiNewFromPartner,
    child: Container(
      width: Spacing.sm + Spacing.xs / 2,
      height: Spacing.sm + Spacing.xs / 2,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        shape: BoxShape.circle,
      ),
    ),
  );
}

/// Asks for one line of text in the app's sheet ([BottomSheetUtils], with
/// its header). Done saves; with a [validator], an entry it refuses keeps the
/// sheet open with the reason under the field. Null when dismissed, or when
/// left empty unless [allowEmpty].
Future<String?> askPlanningText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  int maxLength = 80,
  TextInputType? keyboardType,
  String? hint,
  bool allowEmpty = false,
  String? Function(String value)? validator,
}) => BottomSheetUtils.showDocumentationBottomSheet<String>(
  context: context,
  backgroundColor: Theme.of(context).colorScheme.neutral,
  widget: _PlanningTextSheet(
    title: title,
    label: label,
    initial: initial,
    maxLength: maxLength,
    keyboardType: keyboardType,
    hint: hint,
    validator: validator,
  ),
).then((v) => v == null || (v.isEmpty && !allowEmpty) ? null : v);

/// Owns its controller, so it lives exactly as long as the sheet's route
/// (including the closing animation).
class _PlanningTextSheet extends StatefulWidget {
  const _PlanningTextSheet({
    required this.title,
    required this.label,
    required this.initial,
    required this.maxLength,
    required this.keyboardType,
    required this.hint,
    required this.validator,
  });
  final String title;
  final String label;
  final String initial;
  final int maxLength;
  final TextInputType? keyboardType;
  final String? hint;
  final String? Function(String value)? validator;

  @override
  State<_PlanningTextSheet> createState() => _PlanningTextSheetState();
}

class _PlanningTextSheetState extends State<_PlanningTextSheet> {
  late final _c = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() {
    final value = _c.text.trim();
    final error = value.isEmpty ? null : widget.validator?.call(value);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    popPlanningSheet(context, value);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BottomSheetHeader(
        title: widget.title,
        actionLabel: AppLocalizations.of(context)!.commonSave,
        onPressed: _done,
      ),
      AppTextFormField(
        controller: _c,
        autofocus: true,
        keyboardType: widget.keyboardType ?? TextInputType.text,
        label: widget.label,
        labelColor: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: 0.6),
        hintText: widget.hint,
        errorText: _error,
        textInputAction: TextInputAction.done,
        inputFormatters: [CodePointLengthFormatter(widget.maxLength)],
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onFieldSubmitted: (_) => _done(),
      ),
    ],
  );
}

/// Closes the sheet [context] is in, with [result], once. Done can fire
/// twice (a double tap, or the keyboard's Done and the header's together);
/// popping again would close the note underneath instead.
void popPlanningSheet<T>(BuildContext context, [T? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isCurrent) return;
  Navigator.of(context).pop<T>(result);
}

/// Why [value] is not a web address Planning can link to; null when it is.
String? planningUrlError(BuildContext context, String value) =>
    normalizePlanningUrl(value) == null
        ? AppLocalizations.of(context)!.planning_uiUrlHint
        : null;

/// [planningUrlError] as a form validator for [context].
String? Function(String) planningUrlValidator(BuildContext context) =>
    (value) => planningUrlError(context, value);

/// "villa.example/ubud" -> "https://villa.example/ubud". Null unless the
/// result is an http(s) address with a dotted host (the server re-checks).
String? normalizePlanningUrl(String input) {
  final t = input.trim();
  if (t.isEmpty || t.length > 2048 || t.contains(RegExp(r'\s'))) return null;
  final withScheme =
      RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(t) ? t : 'https://$t';
  final u = Uri.tryParse(withScheme);
  if (u == null ||
      (u.scheme != 'http' && u.scheme != 'https') ||
      !u.host.contains('.'))
    return null;
  return withScheme;
}

String planningMemberName(
  BuildContext context,
  List<PlanningMember> members,
  String? id,
) {
  final l = AppLocalizations.of(context)!;
  for (final m in members) {
    if (m.id == id) {
      return m.displayName.isEmpty ? l.planning_uiMemberPartner : m.displayName;
    }
  }
  return l.planning_uiMemberSomeone;
}

/// Where a Planning push opens: its relationship and plan, or null if the
/// payload is incomplete.
({String relationshipId, String entryId})? planningEntryTarget(
  Map<String, dynamic>? data,
) {
  final rel = data?['relationship_id'];
  final entry = data?['entry_id'];
  if (rel is! String || entry is! String || rel.isEmpty || entry.isEmpty)
    return null;
  return (relationshipId: rel, entryId: entry);
}

/// Shown when a Planning route opens without its plan (e.g. after the app
/// was restored without the push's data). Always offers a way back.
class PlanningUnavailableScreen extends StatelessWidget {
  const PlanningUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CircleAppBar(
      title: Text(AppLocalizations.of(context)!.planning_homeTabPlanning),
    ),
    body: Center(
      child: EmptyStateWidget(
        type: EmptyStateType.custom,
        icon: Icons.checklist_rounded,
        title: AppLocalizations.of(context)!.planning_uiUnavailable,
        actionLabel: AppLocalizations.of(context)!.errorGoBack,
        onAction: () async {
          if (!await Navigator.of(context).maybePop() && context.mounted)
            GoRouter.maybeOf(context)?.go('/home');
        },
      ),
    ),
  );
}

/// Apple Notes-style groups by last activity: Today, Yesterday, Previous 7
/// Days, Previous 30 Days, then month names this year, then years. Groups
/// come out newest first; plans keep their order within a group.
List<({String title, List<PlanningEntrySummary> entries})> planningDateSections(
  List<PlanningEntrySummary> entries,
  DateTime now,
) => [
  for (final g in noteDateSections(entries, (e) => e.lastActivityAt, now))
    (title: g.title, entries: g.items),
];

/// The date on a plan row: the time today, "Yesterday", the weekday this
/// week, else the short date.
String planningRowDate(DateTime at, DateTime now) => noteRowDate(at, now);

String planningCategoryHeroTag(String categoryId) =>
    'planning-category-title-$categoryId';

/// A category's name as a [Hero]: the Planning list row, the category's app
/// bar and its plans' app bars all show it, so it flies between them. The
/// [title] is a [Text]; when the two ends differ in size or weight, the
/// flying name eases from one style to the other instead of jumping.
class PlanningCategoryHero extends StatelessWidget {
  const PlanningCategoryHero({
    super.key,
    required this.categoryId,
    required this.title,
  });
  final String categoryId;
  final Text title;

  @override
  Widget build(BuildContext context) => Hero(
    tag: planningCategoryHeroTag(categoryId),
    flightShuttleBuilder: _flight,
    // Material keeps the text styled while it flies (no underline flash).
    child: Material(type: MaterialType.transparency, child: title),
  );

  static Text? _textOf(BuildContext heroContext) {
    final child = (heroContext.widget as Hero).child;
    final inner = child is Material ? child.child : child;
    return inner is Text ? inner : null;
  }

  static Widget _flight(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final push = direction == HeroFlightDirection.push;
    // 0 is the lower screen (where the name starts on a push), 1 the upper.
    final lower = _textOf(push ? fromHeroContext : toHeroContext);
    final upper = _textOf(push ? toHeroContext : fromHeroContext);
    if (lower == null || upper == null)
      return (toHeroContext.widget as Hero).child;
    final base = DefaultTextStyle.of(toHeroContext).style;
    final from = base.merge(lower.style);
    final to = base.merge(upper.style);
    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: animation,
        builder:
            (_, __) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                upper.data ?? '',
                maxLines: 1,
                softWrap: false,
                style: TextStyle.lerp(from, to, animation.value),
              ),
            ),
      ),
    );
  }
}

/// A category's name in an app bar, in the one style the category screen
/// and its plans share.
class PlanningCategoryTitle extends StatelessWidget {
  const PlanningCategoryTitle({
    super.key,
    required this.categoryId,
    required this.name,
    this.icon,
    this.color,
  });
  final String categoryId;
  final String name;

  /// With both, the category's icon in its colour sits before the name, as
  /// on its row in Planning. Outside the Hero: only the name flies.
  final String? icon;
  final String? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = PlanningCategoryHero(
      categoryId: categoryId,
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
        ),
      ),
    );
    if (icon == null || color == null) return title;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 18,
            backgroundColor: planningCategoryFill(context, color!),
            child: Icon(
              planningIcon(icon!),
              size: 20,
              color: theme.colorScheme.background, // ignore: deprecated_member_use
            ),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Flexible(child: title),
      ],
    );
  }
}

/// Planning's single-date picker: the app's Cupertino wheel, in the app sheet.
///
/// Resolves to the date the wheel shows when the sheet closes ([initial], or
/// today, if it was never turned), so closing it is choosing. [onChanged]
/// sees every turn, for a row that updates live behind the sheet.
Future<DateTime> pickPlanningDate(
  BuildContext context, {
  DateTime? initial,
  ValueChanged<DateTime>? onChanged,
}) async {
  final now = DateTime.now();
  var shown = DateUtils.dateOnly(initial ?? now);
  final min = DateTime(now.year - 5);
  final max = DateTime(now.year + 10, 12, 31);
  await showCupertinoDateTimeSheet(
    context: context,
    mode: CupertinoDatePickerMode.date,
    initialDateTime: shown,
    // A saved date outside the usual window still opens on itself.
    minimumDate: shown.isBefore(min) ? shown : min,
    maximumDate: shown.isAfter(max) ? shown : max,
    sheetHeight: 350.h,
    onChanged: (d) {
      shown = DateUtils.dateOnly(d);
      onChanged?.call(shown);
    },
  );
  return shown;
}

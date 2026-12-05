// The app's one select (owner 2026-12-04: every dropdown opens the liquid
// glass menu). It shows the current choice; a tap grows the glass menu out
// of it, the current choice ticked and scrolled into view.
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:flutter/material.dart';

/// A stand-in for DropdownButton / DropdownButtonFormField.
///
/// With a [decoration] it is a full field (label, border, as the app's
/// text fields); without, a compact picker for inside another field (a
/// currency in an amount, a column's type), with no underline.
///
/// [T] may be nullable: a null item (such as "Not sure") is a real choice.
class GlassSelect<T> extends StatelessWidget {
  const GlassSelect({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.decoration,
  });

  final T? value;

  /// Each choice and its words, in menu order.
  final List<(T, String)> items;

  /// Null: shown, but it doesn't open.
  final ValueChanged<T>? onChanged;
  final InputDecoration? decoration;

  int get _current => items.indexWhere((e) => e.$1 == value);

  Future<void> _open(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || items.isEmpty) return;
    final current = _current;
    // Rows return their index, so a null choice isn't read as "dismissed".
    final picked = await showGlassMenu<int>(
      context: context,
      anchorRect: box.localToGlobal(Offset.zero) & box.size,
      width: decoration == null ? 220 : box.size.width,
      items: [
        for (final (i, (_, label)) in items.indexed)
          GlassMenuItem(value: i, label: label, checked: i == current),
      ],
    );
    if (picked != null && context.mounted) onChanged?.call(items[picked].$1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onChanged != null;
    final current = _current;
    final words = current < 0 ? null : items[current].$2;
    final colour = theme.colorScheme.onSurface.withValues(alpha: enabled ? 1 : 0.38);
    final chevron = Icon(
      Icons.unfold_more_rounded,
      size: 20,
      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: enabled ? 1 : 0.38),
    );

    final Widget look;
    if (decoration case final d?) {
      look = InputDecorator(
        decoration: d
            .applyDefaults(theme.inputDecorationTheme)
            .copyWith(enabled: enabled, suffixIcon: d.suffixIcon ?? chevron),
        isEmpty: words == null,
        child: Text(words ?? '', style: theme.textTheme.titleMedium?.copyWith(color: colour)),
      );
    } else {
      look = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(words ?? '', style: theme.textTheme.titleMedium?.copyWith(color: colour)),
              const SizedBox(width: 2),
              chevron,
            ],
          ),
        ),
      );
    }

    return Builder(
      builder: (context) => Semantics(
        button: true,
        enabled: enabled,
        label: decoration?.labelText,
        value: words,
        excludeSemantics: true,
        onTap: enabled ? () => _open(context) : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? () => _open(context) : null,
          child: look,
        ),
      ),
    );
  }
}

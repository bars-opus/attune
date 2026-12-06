// The app's one select (owner 2026-12-04: every dropdown opens the liquid
// glass menu). It shows the current choice; a tap grows the glass menu out
// of it, the current choice ticked and scrolled into view.
import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/widgets/app_text_form_field.dart';
import 'package:flutter/material.dart';

/// A stand-in for DropdownButton / DropdownButtonFormField.
///
/// With a [decoration] it is a full field (label, border, as the app's
/// text fields); without, a compact picker for inside another field (a
/// currency in an amount, a column's type), with no underline.
///
/// With a [fieldLabel] it looks exactly like the app's text field
/// (AppTextFormField: the label above, the same box), so it lines up
/// beside one, as Quantity and Unit (owner 2026-12-06).
///
/// [T] may be nullable: a null item (such as "Not sure") is a real choice.
class GlassSelect<T> extends StatelessWidget {
  const GlassSelect({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.decoration,
    this.fieldLabel,
    this.labelColor,
  }) : assert(decoration == null || fieldLabel == null, 'one look: decoration or fieldLabel');

  final T? value;

  /// Each choice and its words, in menu order.
  final List<(T, String)> items;

  /// Null: shown, but it doesn't open.
  final ValueChanged<T>? onChanged;
  final InputDecoration? decoration;

  /// The text field look, with this label above the box.
  final String? fieldLabel;

  /// The label's colour in the text field look, as AppTextFormField's.
  final Color? labelColor;

  int get _current => items.indexWhere((e) => e.$1 == value);

  Future<void> _open(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || items.isEmpty) return;
    final current = _current;
    // Rows return their index, so a null choice isn't read as "dismissed".
    final picked = await showGlassMenu<int>(
      context: context,
      anchorRect: box.localToGlobal(Offset.zero) & box.size,
      width: decoration == null && fieldLabel == null ? 220 : box.size.width,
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
    if (fieldLabel case final label?) {
      // Shown, never typed in: the tap opens the menu.
      look = IgnorePointer(
        child: _SelectField(
          label: label,
          labelColor: labelColor,
          words: words ?? '',
          suffix: chevron,
          enabled: enabled,
        ),
      );
    } else if (decoration case final d?) {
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
        label: fieldLabel ?? decoration?.labelText,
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

/// The current choice in an AppTextFormField, read-only.
class _SelectField extends StatefulWidget {
  const _SelectField({
    required this.label,
    required this.labelColor,
    required this.words,
    required this.suffix,
    required this.enabled,
  });
  final String label;
  final Color? labelColor;
  final String words;
  final Widget suffix;
  final bool enabled;

  @override
  State<_SelectField> createState() => _SelectFieldState();
}

class _SelectFieldState extends State<_SelectField> {
  late final _text = TextEditingController(text: widget.words);

  @override
  void didUpdateWidget(_SelectField old) {
    super.didUpdateWidget(old);
    if (_text.text != widget.words) _text.text = widget.words;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextFormField(
    controller: _text,
    label: widget.label,
    labelColor: widget.labelColor,
    readOnly: true,
    enabled: widget.enabled,
    suffixIcon: Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: widget.suffix,
    ),
    // The chevron doesn't stretch the box: as tall as a plain field.
    suffixIconConstraints: const BoxConstraints(minWidth: 32),
  );
}

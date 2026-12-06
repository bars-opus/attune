import 'package:attune/core/widgets/app_date_range_picker.dart';
import 'package:attune/core/widgets/feedback/placeholder_card.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/date_formatter.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/auth/sign_up/presentation/widgets/flow_text_field.dart'
    show FlowErrorLine;
import 'package:attune/features/quiet_states/data/hidden_periods_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<DateTimeRange?> _defaultPick(BuildContext context) =>
    showAppDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

/// Settings -> Hide a period (Spec 7, B9 (d)).
class HiddenPeriodsScreen extends ConsumerStatefulWidget {
  const HiddenPeriodsScreen({super.key, this.pickRange = _defaultPick});

  static const routeName = '/settings/hidden-periods';

  final Future<DateTimeRange?> Function(BuildContext context) pickRange;

  @override
  ConsumerState<HiddenPeriodsScreen> createState() =>
      _HiddenPeriodsScreenState();
}

class _HiddenPeriodsScreenState extends ConsumerState<HiddenPeriodsScreen> {
  List<HiddenPeriod>? _periods;
  // Couldn't be read (settings audit): said, with Try again, never an
  // empty list that reads as "nothing hidden".
  bool _loadFailed = false;
  bool _busy = false;

  HiddenPeriodsService get _service => ref.read(hiddenPeriodsServiceProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final periods = await _service.mine();
      if (mounted) {
        setState(() {
          _periods = periods;
          _loadFailed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _periods = null;
          _loadFailed = true;
        });
      }
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't change it. Try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final range = await widget.pickRange(context);
    if (range == null || !mounted) return;
    await _run(() => _service.add(range.start, range.end));
  }

  String _label(HiddenPeriod p) =>
      '${MyDateFormat.toDateShort(p.startsOn)} to ${MyDateFormat.toDateShort(p.endsOn)}';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final periods = _periods;
    return Scaffold(
      appBar: CircleAppBar(title: const Text('Hide a period')),
      body: ListView(
        padding: EdgeInsets.all(Spacing.lg.w),
        children: [
          Text(
            "Dates you hide never come back on On this day or as memory "
            'prompts, for you only. Your moments stay where they are.',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Gap(Spacing.lg.h),
          // Still placeholders while the dates load, no spinner (owner
          // 2026-12-02); read out once.
          if (_loadFailed) ...[
            FlowErrorLine(
              text:
                  "Couldn't load your hidden periods. Check your connection "
                  'and try again.',
              liveRegion: true,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
            Gap(Spacing.sm.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed:
                    _busy
                        ? null
                        : () {
                          setState(() => _loadFailed = false);
                          _load();
                        },
                child: const Text('Try again'),
              ),
            ),
          ] else if (periods == null)
            Semantics(
              liveRegion: true,
              label: 'Loading your hidden periods',
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlaceholderCard(lines: [0.6]),
                  PlaceholderCard(lines: [0.5]),
                ],
              ),
            )
          else
            for (final p in periods)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.visibility_off_outlined),
                title: Text(_label(p)),
                trailing: IconButton(
                  tooltip: 'Show again',
                  icon: const Icon(Icons.close),
                  onPressed:
                      _busy ? null : () => _run(() => _service.remove(p.id)),
                ),
              ),
          Gap(Spacing.md.h),
          OutlinedButton.icon(
            onPressed: _busy ? null : _add,
            icon: const Icon(Icons.add),
            label: const Text('Add a period'),
          ),
        ],
      ),
    );
  }
}

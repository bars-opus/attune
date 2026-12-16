import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/safety/data/dating_lock_store.dart';
import 'package:attune/features/safety/data/safety_pin_store.dart';
import 'package:attune/features/safety/domain/safety_pin.dart';
import 'package:attune/features/safety/presentation/widgets/pin_keypad.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the current-PIN step is for.
enum _CurrentFor { change, remove, everyOpenOff }

enum _Step { overview, choose, confirm, current }

/// What went wrong on the PIN keypad; the screen maps it to text.
enum _PinError { saveFailed, digits, mismatch, wait, wrong }

/// Settings → Safety PIN (Spec 2; research 06 §3 F2 (6)).
class SafetyPinScreen extends ConsumerStatefulWidget {
  const SafetyPinScreen({super.key, this.store});

  final SafetyPinStore? store;

  @override
  ConsumerState<SafetyPinScreen> createState() => _SafetyPinScreenState();
}

class _SafetyPinScreenState extends ConsumerState<SafetyPinScreen> {
  SafetyPinStore get _store => widget.store ?? SafetyPinStore.instance;

  bool? _hasPin;
  bool _everyOpen = false;
  _Step _step = _Step.overview;
  _CurrentFor _currentFor = _CurrentFor.change;
  String _entry = '';
  String _chosen = '';
  _PinError? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final has = await _store.hasPin();
    final every = has && await _store.everyOpen();
    if (!mounted) return;
    setState(() {
      _hasPin = has;
      _everyOpen = every;
    });
  }

  void _go(_Step step, {_CurrentFor? purpose}) => setState(() {
    _step = step;
    if (purpose != null) _currentFor = purpose;
    _entry = '';
    _error = null;
  });

  Future<void> _next() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _advance(_entry);
    } catch (_) {
      // A keystore that can't be written must not leave the screen stuck
      // (review M-2).
      if (mounted) {
        setState(() {
          _entry = '';
          _error = _PinError.saveFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _advance(String pin) async {
    switch (_step) {
      case _Step.choose:
        if (!isValidPin(pin)) {
          setState(() {
            _error = _PinError.digits;
            _entry = '';
          });
          return;
        }
        _chosen = pin;
        _go(_Step.confirm);
      case _Step.confirm:
        if (pin != _chosen) {
          setState(() {
            _error = _PinError.mismatch;
            _entry = '';
            _step = _Step.choose;
          });
          return;
        }
        await _store.setPin(pin);
        _chosen = '';
        await _load();
        _go(_Step.overview);
      case _Step.current:
        final r = await _store.check(pin);
        if (r.result != PinCheck.ok) {
          setState(() {
            _entry = '';
            _error =
                r.result == PinCheck.waiting
                    ? _PinError.wait
                    : _PinError.wrong;
          });
          return;
        }
        switch (_currentFor) {
          case _CurrentFor.change:
            _go(_Step.choose);
          case _CurrentFor.remove:
            await _store.clearAll();
            // Spec 1 W3b (review M-3): with no PIN the Dating lock would
            // promise what it can't keep, so it goes off with the PIN.
            // Never blocks the removal (safety code logs nothing).
            try {
              await ref.read(datingLockProvider.notifier).set(false);
            } catch (_) {}
            await _load();
            _go(_Step.overview);
          case _CurrentFor.everyOpenOff:
            await _store.setEveryOpen(false);
            await _load();
            _go(_Step.overview);
        }
      case _Step.overview:
        break;
    }
  }

  String _prompt(AppLocalizations l) => switch (_step) {
    _Step.choose => l.safety_pinChoose,
    _Step.confirm => l.safety_pinEnterAgain,
    _Step.current => l.safety_pinEnterCurrent,
    _Step.overview => '',
  };

  String _errorText(AppLocalizations l, _PinError e) => switch (e) {
    _PinError.saveFailed => l.safety_pinSaveFailed,
    _PinError.digits => l.safety_pinDigitsRule,
    _PinError.mismatch => l.safety_pinMismatch,
    _PinError.wait => l.safety_pinWait,
    _PinError.wrong => l.safety_pinWrong,
  };

  Widget _entryStep(TextTheme text, ColorScheme scheme) {
    final l = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Spacing.lg.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_prompt(l), style: text.titleMedium, textAlign: TextAlign.center),
            SizedBox(
              height: 32,
              child:
                  _error == null
                      ? null
                      : Center(
                        child: Text(
                          _errorText(l, _error!),
                          style: text.bodyMedium?.copyWith(color: scheme.error),
                        ),
                      ),
            ),
            PinKeypad(
              length: _entry.length,
              enabled: !_busy,
              onDigit:
                  (d) => setState(() {
                    if (_entry.length < 8) _entry += d;
                  }),
              onDelete:
                  () => setState(() {
                    if (_entry.isNotEmpty) {
                      _entry = _entry.substring(0, _entry.length - 1);
                    }
                  }),
            ),
            Gap(Spacing.md.h),
            FilledButton(
              onPressed: _entry.length >= 4 && !_busy ? _next : null,
              child: Text(l.safety_next),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overview(TextTheme text, ColorScheme scheme) {
    final l = AppLocalizations.of(context)!;
    final hasPin = _hasPin ?? false;
    return ListView(
      padding: EdgeInsets.all(Spacing.lg.w),
      children: [
        Text(
          l.safety_pinIntro,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        Gap(Spacing.lg.h),
        if (!hasPin)
          FilledButton(
            onPressed: () => _go(_Step.choose),
            child: Text(l.safety_pinSet),
          )
        else ...[
          InfoRowWidget(
            title: l.safety_pinEveryOpen,
            subtitle: '',
            icon: Icons.lock_clock_outlined,
            showAvatar: false,
            showDivider: false,
            isToggleItem: true,
            toggleValue: _everyOpen,
            onToggleChanged: (on) async {
              if (on) {
                await _store.setEveryOpen(true);
                await _load();
              } else {
                // Turning protection down needs the PIN (review I12).
                _go(_Step.current, purpose: _CurrentFor.everyOpenOff);
              }
            },
          ),
          Gap(Spacing.md.h),
          OutlinedButton(
            onPressed: () => _go(_Step.current, purpose: _CurrentFor.change),
            child: Text(l.safety_pinChange),
          ),
          Gap(Spacing.sm.h),
          TextButton(
            onPressed: () => _go(_Step.current, purpose: _CurrentFor.remove),
            child: Text(l.safety_pinRemove),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: CircleAppBar(
        title: Text(AppLocalizations.of(context)!.safety_pinTitle),
        leading:
            _step == _Step.overview
                ? null
                : CircleBackButton(onPressed: () => _go(_Step.overview)),
      ),
      body:
          _hasPin == null
              ? const SizedBox.shrink()
              : _step == _Step.overview
              ? _overview(text, scheme)
              : _entryStep(text, scheme),
    );
  }
}

/// The one-time "Set a Safety PIN" offer on Support resources (F2 (6)).
class SafetyPinPromptCard extends StatefulWidget {
  const SafetyPinPromptCard({super.key, this.store});

  final SafetyPinStore? store;

  static const dismissedKey = 'safety_pin_prompt_dismissed';

  @override
  State<SafetyPinPromptCard> createState() => _SafetyPinPromptCardState();
}

class _SafetyPinPromptCardState extends State<SafetyPinPromptCard> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = widget.store ?? SafetyPinStore.instance;
    final prefs = await SharedPreferences.getInstance();
    final show =
        !(prefs.getBool(SafetyPinPromptCard.dismissedKey) ?? false) &&
        !await store.hasPin();
    if (mounted) setState(() => _show = show);
  }

  Future<void> _dismiss() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(SafetyPinPromptCard.dismissedKey, true);
    if (mounted) setState(() => _show = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(bottom: Spacing.md.h),
      child: CardInkWell(
        // The words to the left, the buttons in the middle (owner
        // 2026-12-02).
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.safety_pinPromptTitle,
              style: text.titleSmall,
            ),
            Gap(Spacing.xs.h),
            Text(
              l.safety_pinPromptBody,
              style: text.bodyMedium,
            ),
            // A little more room before the buttons (owner 2026-12-02).
            Gap(Spacing.md.h),
            // Side by side in the middle; one under the other when they don't
            // fit (large text, a narrow sheet).
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Spacing.sm.w,
              runSpacing: Spacing.sm.h,
              children: [
                // A round outlined button (owner 2026-12-02).
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    minimumSize: const Size(64, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    visualDensity: VisualDensity.standard,
                    // One size for both (owner 2026-12-02): the theme gives
                    // outlined buttons 16, filled ones 14.
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: _dismiss,
                  child: Text(l.flow_notNow),
                ),
                // The same size as Not now (owner 2026-12-02).
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    visualDensity: VisualDensity.standard,
                    // One size for both (owner 2026-12-02): the theme gives
                    // outlined buttons 16, filled ones 14.
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => context.pushNamed('safetyPin'),
                  child: Text(l.safety_pinPromptSet),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

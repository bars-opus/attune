// Dictation (speech to text in place): every timeout and budget in one
// place (plan docs/superpowers/plans/2026-12-03-dictation.md, Scoping C).

/// Silence after the words that ends a session.
const Duration kDictationPauseFor = Duration(seconds: 3);

/// How long a session waits for its first words. The platform's quiet clock
/// runs from the tap and resets only on recognised words, so a breath
/// before speaking, or a slow first word, ended a 3 s session with nothing
/// ("didn't catch that", owner 2026-12-12). Shortened to
/// [kDictationPauseFor] once words arrive.
const Duration kDictationLeadIn = Duration(seconds: 8);

/// The longest session. Server recognisers stop near one minute.
const Duration kDictationListenFor = Duration(seconds: 60);

/// Preparing → listening watchdog, armed once permission is settled.
const Duration kDictationStartTimeout = Duration(seconds: 5);

/// The plugin's `finalTimeout`: after a stop, the last partial becomes the
/// final result if the recogniser sends none within this time.
const Duration kDictationFinalTimeout = Duration(milliseconds: 1500);

/// Our own backstop after Stop: the last words are committed if the
/// platform hasn't ended the session by then.
const Duration kDictationFinaliseWatchdog = Duration(seconds: 2);

/// How long a calm message bubble stays.
const Duration kDictationMessageHold = Duration(seconds: 4);

/// Cap on any string the recogniser hands us, in Unicode code points.
const int kDictationMaxWordsCodePoints = 4000;

/// Provisional words are painted at this alpha of the text colour.
const double kDictationProvisionalAlpha = 0.5;

/// When the phone can't recognise this language on the device, listen once
/// more with the phone's own (Apple/Google) recogniser. Disclosed in the
/// first-use explanation and the manual (Decision 4, Open question 1: the
/// owner allowed it on 2026-12-03). Never a third-party service.
const bool kDictationAllowPlatformFallback = true;

/// The `dictation` flag read (couple-link precedent).
const Duration kDictationFlagTimeout = Duration(seconds: 10);

/// Review I1/I4: a platform end with no final result waits this long
/// before it ends the session, because Android and iOS send the error that
/// explains it after the end (an Android on-device language gap must reach
/// the session as that error, not as "didn't catch that").
const Duration kDictationEndGrace = Duration(milliseconds: 300);

/// Review I1: after a cancel, the next listen waits until the cancelled
/// listen's late callbacks have arrived: its end, then this long with no
/// more callbacks ...
const Duration kDictationSettleQuiet = Duration(milliseconds: 200);

/// ... or this long at most.
const Duration kDictationSettleMax = Duration(seconds: 1);

/// Review I3: what a phone can't do (no recogniser, restricted, no
/// on-device speech for a locale) is remembered this long, then checked
/// again.
const Duration kDictationDeviceFactTtl = Duration(days: 7);

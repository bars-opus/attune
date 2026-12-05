import 'package:flutter/material.dart' show Durations;
import 'package:flutter/widgets.dart';

/// Tween fallbacks for widgets that use an implicit/explicit tween rather than a
/// physics simulation. Kept in the 150–320ms band (Spec §2 rule 4).
const Duration kSettleDuration = Duration(milliseconds: 280);
const Curve kSettleCurve = Curves.easeOutBack;

/// A new list item opening room for itself. Slightly longer than a plain
/// settle: the eye is tracking everything above it moving, not just the
/// item itself. easeOutCubic rather than easeOutBack — an overshoot here
/// would bounce the whole list above it, not just the arriving bubble.
const Duration kMakeRoomDuration = Duration(milliseconds: 320);
const Curve kMakeRoomCurve = Curves.easeOutCubic;

/// A list item leaving: its room closes fast at first and slows to a stop
/// (owner 2026-12-04), never a slow start then a snap. Used as the reverse
/// of [kMakeRoomCurve]: played from 1 to 0, an ease-in curve gives the
/// fast-start, slow-finish motion on screen.
const Curve kLeaveRoomCurve = Curves.easeInCubic;

/// A list item moving to its new place when the list is re-sorted, filtered
/// or put back. Emphasized decelerate: it sets off promptly and glides into
/// place, so the eye can follow each item to where it landed.
const Duration kReorderDuration = Duration(milliseconds: 320);
const Curve kReorderCurve = Cubic(0.05, 0.7, 0.1, 1.0);

/// A payload travelling from its source control to the surface that receives
/// it (for example composer -> message bubble or reaction menu -> bubble).
/// Long enough for the eye to follow the path, but still below the point at
/// which sending starts to feel delayed.
const Duration kPayloadFlightDuration = Duration(milliseconds: 440);

/// A sign-in step's words flying to the next step (A1's name, A3's
/// number): long enough to ease in and out evenly (owner 2026-11-28).
const Duration kFlowWordFlightDuration = Duration(milliseconds: 760);

/// The brief impact after a reaction payload reaches its bubble: one compact
/// expand-compress-settle beat with a fading ripple, not a second full motion.
const Duration kReactionLandingDuration = Duration(milliseconds: 360);

/// Ambient/celebration primitives (Master Spec §17.4: animation durations live
/// in tokens, never as raw literals at call sites).
const Duration kGlowBreathPeriod = Duration(milliseconds: 1600);
const Duration kGlowSettleRamp = Duration(milliseconds: 400);
const Duration kBreathingDotsPeriod = Duration(milliseconds: 1200);
const Duration kShimmerSweepCalm = Duration(milliseconds: 1600);
const Duration kShimmerSweepExpressive = Duration(milliseconds: 1100);

/// Reconnect-cascade stagger step per list position (clamped at call site).
const int kCascadeStepCalmMs = 35;
const int kCascadeStepExpressiveMs = 70;

/// How long after a message arrives its one-time arrival animation may still
/// play. A row first built later than this (the reader was scrolled up, in a
/// game, or backgrounded) is simply there — iMessage never replays an arrival
/// minutes late under your finger.
const Duration kArrivalAnimationWindow = Duration(milliseconds: 1500);

/// Spec 1 §2.2 (W2): the sign-in and onboarding steps. Material 3 durations;
/// every step stays inside the 150–320 ms band.
const Duration kStepForwardDuration = Durations.medium2; // 300 ms
const Duration kStepBackDuration = Durations.medium1; // 250 ms

/// The entry flow's choreographed steps (owner 2026-11-28, amending
/// §2.2's 150–320 ms band for the sign-in flow): the chrome holds while the
/// words leave and then cascade in, which needs a little longer to read.
const Duration kFlowStepForwardDuration = Duration(milliseconds: 520);
const Duration kFlowStepBackDuration = Duration(milliseconds: 420);

/// The outgoing step has faded out by this point of either step.
const Duration kStepFadeOutDuration = Duration(milliseconds: 90);

/// Replaces every step (and the preview sheet) when reduce motion is on.
const Duration kReducedMotionFade = Durations.short3; // 150 ms

/// An option being selected: state layer and check.
const Duration kSelectionDuration = Durations.short3; // 150 ms

/// A correct code: the check fades in, holds, then the flow moves on.
const Duration kCodeAcceptedHold = Duration(milliseconds: 400);

/// A correct code with motion (owner 2026-11-28): the boxes gather in the
/// middle, become one circle and a check draws in; then the flow moves on.
const Duration kCodeAcceptedAnimation = Duration(milliseconds: 1600);

/// The ceiling for the one calm celebration per path.
const Duration kCelebrationMaxDuration = Durations.long4; // 600 ms

/// The shared-axis slide distance in logical pixels, negated right to left.
const double kSharedAxisOffset = 30;

/// Dictation (plan 2026-12-03): how quickly the mic's level ring follows the
/// voice (one sound-level reading to the next).
const Duration kDictationLevelResponse = Duration(milliseconds: 90);

/// Dictation: committed words fading from provisional to full (plain
/// fields; text blocks settle at once).
const Duration kDictationSettleDuration = Duration(milliseconds: 240);
const Curve kDictationSettleCurve = Curves.easeOutCubic;

/// Dictation: the mic morphing to its stop state and back (the glyph's
/// IconCrossfade, the stop disc, the level ring fading out).
const Duration kDictationMorphDuration = Duration(milliseconds: 200);

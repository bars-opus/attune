// lib/features/opinions/presentation/screen/quote_compose_screen.dart

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/utils/relationship_status_display.dart';
import 'package:attune/features/opinions/data/models/opinion_model.dart';
import 'package:attune/features/opinions/presentation/providers/opinion_providers.dart';
import 'package:attune/features/opinions/presentation/widgets/quoted_opinion_preview.dart';
import 'package:attune/core/metrics/metric_counter.dart';
import 'package:attune/features/opinions/domain/content_filter_error.dart';
import 'package:attune/features/opinions/presentation/widgets/content_filter_notice.dart';
import 'package:attune/features/opinions/presentation/providers/opinions_safety_provider.dart';
import 'package:attune/features/opinions/presentation/widgets/need_support_link.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Composes a quote: your own opinion, with the opinion you are quoting
/// embedded beneath it (ATTUNE_MASTER_SPEC.md §8.11 "Quotes").
///
/// Mirrors [OpinionComposeScreen] — same field, counter, Post action
/// and `Navigator.pop(context, true)` success contract — because a quote goes
/// through the same posting path as any opinion and should feel like one. The
/// only differences are the embedded preview and the absence of a poll
/// composer (a quote's payload is the reference; a poll on top would be two
/// unrelated attachments on one post).
class QuoteComposeScreen extends ConsumerStatefulWidget {
  /// The opinion the user tapped Quote on. Only its id is sent to the server —
  /// the RPC re-targets to the underlying original if this is itself a quote,
  /// so no chain-walking happens on the client.
  final OpinionModel quotedOpinion;

  const QuoteComposeScreen({super.key, required this.quotedOpinion});

  @override
  ConsumerState<QuoteComposeScreen> createState() => _QuoteComposeScreenState();
}

class _QuoteComposeScreenState extends ConsumerState<QuoteComposeScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isSubmitting = false;

  /// Spec 1 W9a: the content filter's refusal, shown under the field.
  ContentFilterReason? _filterReason;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Matches OpinionComposeScreen's limits — a quote is a post (§8.11).
  static const int maxContentLength = 5000;
  static const int minContentLength = 10;

  String _getRemainingCharacters() {
    final remaining = maxContentLength - _controller.text.length;
    return AppLocalizations.of(context)!.opinions_charsLeft(remaining);
  }

  bool _isPostEnabled() {
    return _controller.text.trim().length >= minContentLength && !_isSubmitting;
  }

  Future<void> _postQuote() async {
    if (!_isPostEnabled()) return;
    // Same phone-verified gate as posting — a quote is a post (§8.11
    // "Participation gate").
    if (ref.read(currentUserIdProvider) == null) {
      context.showInfoSnackbar(
        AppLocalizations.of(context)!.opinions_needPhoneQuote,
      );
      return;
    }

    final content = _controller.text.trim();
    final metrics = ref.read(metricCounterProvider); // Spec 1 W9a
    setState(() {
      _isSubmitting = true;
      _filterReason = null; // a repeat refusal re-announces (Spec 1 W9a)
    });

    try {
      await postQuoteOpinion(
        ref,
        content: content,
        quotedOpinionId: widget.quotedOpinion.id,
      );
      if (mounted) {
        // Same signal OpinionComposeScreen returns: the call site invalidates
        // the feeds and scrolls to top so the new post is visible.
        Navigator.pop(context, true);
      }
    } catch (e) {
      // Spec 1 W9a: a filter refusal shows under the field; the draft stays.
      final reason = ContentFilterReason.of(e);
      if (reason != null) {
        metrics.bump(reason.metric);
        if (mounted) setState(() => _filterReason = reason);
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.opinions_postFailed(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final status =
        ref.watch(userRelationshipStatusProvider).valueOrNull ?? 'single';

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: true,
          title: Text(
            AppLocalizations.of(context)!.opinions_quoteTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          actions: [
            if (_controller.text.trim().length >= minContentLength)
              Padding(
                padding: EdgeInsets.only(right: Spacing.md.w),
                child: AppButton(
                  label: AppLocalizations.of(context)!.opinions_post,
                  onPressed: _isPostEnabled() ? _postQuote : null,
                  size: ButtonSize.medium,
                  width: 90.w,
                  isLoading: _isSubmitting,
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(Spacing.lg.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Your own status — the quote is attributed to you, not to the
              // author you are quoting.
              Text(
                statusDisplayFor(status),
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Gap(Spacing.md.h),
              AppTextFormField(
                controller: _controller,
                focusNode: _focusNode,
                hintText: AppLocalizations.of(context)!.opinions_quoteHint,
                maxLines: 6,
                minLines: 3,
                maxLength: maxContentLength,
                onChanged: (_) => setState(() => _filterReason = null),
                enabled: !_isSubmitting,
                label: '',
              ),
              if (_filterReason != null)
                ContentFilterNotice(reason: _filterReason!),
              // Spec 1 W9b: in compose, whatever is typed (flag on only).
              if (ref.watch(opinionsSafetyProvider)) const NeedSupportLink(),
              Gap(Spacing.sm.h),
              Text(
                _getRemainingCharacters(),
                style: textTheme.bodySmall?.copyWith(
                  color:
                      _controller.text.length > maxContentLength
                          ? colorScheme.error
                          : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Gap(Spacing.md.h),
              // The opinion being quoted, rendered exactly as it will appear
              // inside the posted quote's card — the same non-interactive
              // preview widget, so what you see composing is what ships.
              QuotedOpinionPreview(quotedOpinionId: widget.quotedOpinion.id),
            ],
          ),
        ),
      ),
    );
  }
}

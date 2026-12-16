// Planning workspace Round 2: the Wishlist block — two sides, a secret
// "I'll get this", Given, private "Ideas for {name}" and "Ours — to sort"
// (plan docs/superpowers/plans/2026-12-05-planning-workspace-round2.md).
//
// Everything secret is decided by the server: a wish says only whether the
// viewer is getting it (claimedByMe), ideas and notices arrive only for
// their owner, and the total is the viewer's own. This view never works
// out anything about the partner's claims.
import 'package:attune/app/theme/design_tokens.dart';
import 'package:attune/core/ui/glass/glass.dart';
import 'package:attune/core/ui/feedback/haptics.dart';
import 'package:attune/core/ui/motion/animated_keyed_column.dart';
import 'package:attune/core/ui/motion/petal_bloom.dart';
import 'package:attune/core/widgets/app_divider.dart';
import 'package:attune/home/widgets/semantic_container_widget.dart';
import 'package:flutter/material.dart';
import 'package:attune/i10n/generated/app_localizations.dart';
import 'package:attune/features/quiet_states/presentation/quiet_state_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/planning_models.dart';
import '../../domain/planning_money.dart';
import '../../domain/planning_todos.dart' show planningFirstName;
import '../planning_providers.dart';
import '../planning_ui.dart';
import '../planning_workspace_flag.dart';
import 'link_block_view.dart' show PlanningPreviewImage;
import 'wish_editor_sheet.dart';

enum _WishMenu { edit, delete, give, unclaim, notYet }

enum _IdeaMenu { edit, delete }

class WishlistBlockView extends ConsumerWidget {
  const WishlistBlockView({
    super.key,
    required this.args,
    required this.block,
    required this.detail,
    this.menu,
  });

  final PlanningEntryArgs args;
  final PlanningBlock block;
  final PlanningEntryDetail detail;

  /// The block's options menu, in the heading row.
  final Widget? menu;

  PlanningEntryController _ctl(WidgetRef ref) => ref.read(planningEntryProvider(args).notifier);

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) showPlanningError(context, e);
    }
  }

  Future<void> _give(BuildContext context, WidgetRef ref, PlanningItem w, String partner) async {
    final ok = await planningConfirm(
      context,
      title: AppLocalizations.of(context)!.planning_wishlistGiveTitle,
      message: AppLocalizations.of(context)!.planning_wishlistGiveMessage(partner),
      confirmText: AppLocalizations.of(context)!.planning_wishlistGiveConfirm,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => _ctl(ref).giveWish(block.id, w));
  }

  /// "I got it" / "We got it" (owner 2026-12-07): a light tap and petals at
  /// once (none while quiet or with reduce motion); "Not yet" undoes it.
  Future<void> _got(BuildContext context, WidgetRef ref, PlanningItem w, bool on) async {
    if (on) {
      ref.read(hapticsProvider).light();
      if (!ref.read(isQuietProvider)) showPetalBloom(context, origin: const Offset(0.5, 0.35));
    }
    await _run(context, () => _ctl(ref).setWishGot(block.id, w, on));
  }

  Future<void> _deleteWish(BuildContext context, WidgetRef ref, PlanningItem w) async {
    final ok = await planningConfirm(
      context,
      title: AppLocalizations.of(context)!.planning_wishlistRemoveWishTitle,
      message: AppLocalizations.of(context)!.planning_wishlistRemoveWishMessage(w.text),
      confirmText: AppLocalizations.of(context)!.planning_wishlistRemove,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => _ctl(ref).deleteWish(block.id, w));
  }

  Future<void> _deleteIdea(BuildContext context, WidgetRef ref, PlanningWishIdea d) async {
    final ok = await planningConfirm(
      context,
      title: AppLocalizations.of(context)!.planning_wishlistRemoveIdeaTitle,
      message: AppLocalizations.of(context)!.planning_wishlistRemoveIdeaMessage(d.text),
      confirmText: AppLocalizations.of(context)!.planning_wishlistRemove,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => _ctl(ref).deleteWishIdea(block.id, d));
  }

  void _open(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = ref.watch(planningWorkspaceR2OnProvider);
    final me = ref.watch(planningCurrentUserIdProvider);
    final partnerMember = detail.members.where((m) => m.id != me).firstOrNull;
    final partner = planningFirstName(partnerMember?.displayName) ?? l.planning_wishlistYourPartner;
    final currency = detail.entry.currency;

    final heading = Row(
      children: [
        Expanded(child: Text(block.title ?? l.planning_wishlistTitle, style: theme.textTheme.titleMedium)),
        if (menu != null) menu!,
      ],
    );

    // Flag off: a plain list of names, nothing to act on.
    if (!on) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          for (final w in block.items)
            Padding(padding: const EdgeInsets.symmetric(vertical: Spacing.xs), child: Text(w.text)),
        ],
      );
    }
    if (detail.entry.isTemplate) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          Text(l.planning_wishlistTemplateNote, style: TextStyle(color: scheme.outline)),
        ],
      );
    }

    // Got wishes (owner 2026-12-07) sit at the bottom of their section.
    List<PlanningItem> gotLast(Iterable<PlanningItem> ws) =>
        [...ws.where((w) => !w.wishGotSelf), ...ws.where((w) => w.wishGotSelf)];
    final toSort = gotLast([for (final w in block.items) if (w.wishOwner == null) w]);
    final mine = gotLast([for (final w in block.items) if (w.wishOwner != null && w.wishOwner == me) w]);
    final theirs = gotLast([for (final w in block.items) if (w.wishOwner != null && w.wishOwner != me) w]);

    Widget wishMenu(PlanningItem w) => GlassMenuButton<_WishMenu>(
      tooltip: l.planning_wishlistOptions,
      onSelected: (m) => switch (m) {
        _WishMenu.edit => showWishEditor(context, ref, args: args, block: block, wish: w, currency: currency),
        _WishMenu.delete => _deleteWish(context, ref, w),
        _WishMenu.notYet => _got(context, ref, w, false),
        _ => Future<void>.value(),
      },
      itemBuilder: (_) => [
        GlassMenuItem(value: _WishMenu.edit, label: l.planning_wishlistEdit),
        // Only a wish we got ourselves can be undone; a gift stands.
        if (w.wishGotSelf) GlassMenuItem(value: _WishMenu.notYet, label: l.planning_wishlistNotYet),
        GlassMenuItem(value: _WishMenu.delete, label: l.planning_wishlistRemove, destructive: true),
      ],
    );

    Widget status(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const Gap(Spacing.xs),
        Flexible(child: Text(text, style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary))),
      ],
    );

    List<Widget> rows(List<PlanningItem> list, Widget? Function(PlanningItem) actions,
            {Widget? Function(PlanningItem)? trailing, void Function(PlanningItem)? onTap}) =>
        [
          for (final (i, w) in list.indexed)
            KeyedSubtree(
              key: ValueKey('wish-${w.id}'),
              child: _divided(last: i == list.length - 1, _WishRow(
                name: w.text,
                mostWanted: w.details.important,
                priceMinor: w.amountMinor,
                currency: w.currency ?? currency,
                notes: w.details.notes,
                url: w.url,
                preview: w.linkPreview,
                actions: actions(w),
                trailing: trailing?.call(w),
                onTap: onTap == null ? null : () => onTap(w),
              )),
            ),
        ];

    final children = <Widget>[
      heading,
      // The caller's private notices: a wish they were getting was removed.
      for (final n in block.wishNotices)
        _Notice(
          key: ValueKey('notice-${n.id}'),
          text: () {
            final who =
                planningFirstName(detail.members.where((m) => m.id == n.wisher).firstOrNull?.displayName) ?? partner;
            return n.got
                ? l.planning_wishlistNoticeGot(who, n.text)
                : l.planning_wishlistNoticeRemoved(who, n.text);
          }(),
          onDismiss: () => _run(context, () => _ctl(ref).dismissWishNotice(block.id, n.id)),
        ),
      if (toSort.isNotEmpty) ...[
        _SectionTitle(text: l.planning_wishlistSectionOurs),
        AnimatedKeyedColumn(
          // Settles in as the plan opens (owner 2026-12-08).
          cascadeIn: true,
          children: rows(
            toSort,
            (w) => Wrap(
              spacing: Spacing.xs,
              children: [
                if (w.wishGivenAt != null)
                  w.wishGotSelf
                      ? status(Icons.check_circle_rounded, l.planning_wishlistGotIt)
                      : status(Icons.check_circle_outline_rounded, l.planning_wishlistGiven)
                else
                  TextButton.icon(
                    // An empty circle, as a radio button (owner 2026-12-07).
                    icon: const Icon(Icons.radio_button_unchecked_rounded),
                    label: Text(l.planning_wishlistWeGotIt),
                    onPressed: () => _got(context, ref, w, true),
                  ),
                TextButton(
                  onPressed: me == null ? null : () => _run(context, () => _ctl(ref).setWishOwner(block.id, w, me)),
                  child: Text(l.planning_wishlistMoveToMine),
                ),
                if (partnerMember != null)
                  TextButton(
                    onPressed: () => _run(context, () => _ctl(ref).setWishOwner(block.id, w, partnerMember.id)),
                    child: Text(l.planning_wishlistMoveToPartner(partner)),
                  ),
              ],
            ),
            trailing: wishMenu,
            onTap: (w) => showWishEditor(context, ref, args: args, block: block, wish: w, currency: currency),
          ),
        ),
      ],
      _SectionTitle(text: l.planning_wishlistSectionMine),
      AnimatedKeyedColumn(
        // Settles in as the plan opens (owner 2026-12-08).
        cascadeIn: true,
        children: rows(
          mine,
          (w) {
            if (w.wishGotSelf) return status(Icons.check_circle_rounded, l.planning_wishlistGotIt);
            if (w.wishGivenAt != null) return status(Icons.redeem_rounded, l.planning_wishlistReceived);
            // Bought it myself (owner 2026-12-07).
            return TextButton.icon(
              // An empty circle, as a radio button (owner 2026-12-07).
              icon: const Icon(Icons.radio_button_unchecked_rounded),
              label: Text(l.planning_wishlistIGotIt),
              onPressed: () => _got(context, ref, w, true),
            );
          },
          trailing: wishMenu,
          onTap: (w) => showWishEditor(context, ref, args: args, block: block, wish: w, currency: currency),
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: Text(l.planning_wishlistAddWish),
          onPressed: () => showWishEditor(context, ref, args: args, block: block, currency: currency),
        ),
      ),
      // A line under Add a wish, before what follows (owner 2026-12-07).
      const Padding(
        key: ValueKey('wish-add-divider'),
        padding: EdgeInsets.symmetric(vertical: Spacing.xs),
        child: AppDivider(),
      ),
      if (theirs.isNotEmpty) ...[
        _SectionTitle(text: l.planning_wishlistSectionPartner(partner)),
        AnimatedKeyedColumn(
          // Settles in as the plan opens (owner 2026-12-08).
          cascadeIn: true,
          children: rows(
            theirs,
            (w) {
              if (w.wishGotSelf) return status(Icons.check_circle_rounded, l.planning_wishlistPartnerGotThis(partner));
              if (w.wishGivenAt != null) {
                return status(
                  Icons.redeem_rounded,
                  w.claimedByMe ? l.planning_wishlistYouGave : l.planning_wishlistGivenByPartner,
                );
              }
              if (w.claimedByMe) return status(Icons.card_giftcard_rounded, l.planning_wishlistYoureGetting);
              return TextButton.icon(
                icon: const Icon(Icons.card_giftcard_rounded),
                label: Text(l.planning_wishlistIllGet),
                onPressed: () => _run(context, () => _ctl(ref).claimWish(block.id, w, true)),
              );
            },
            trailing: (w) => w.claimedByMe && w.wishGivenAt == null
                ? GlassMenuButton<_WishMenu>(
                    tooltip: l.planning_wishlistGiftOptions,
                    onSelected: (m) => switch (m) {
                      _WishMenu.give => _give(context, ref, w, partner),
                      _WishMenu.unclaim => _run(context, () => _ctl(ref).claimWish(block.id, w, false)),
                      _ => Future<void>.value(),
                    },
                    itemBuilder: (_) => [
                      GlassMenuItem(value: _WishMenu.give, label: l.planning_wishlistGiveConfirm),
                      GlassMenuItem(value: _WishMenu.unclaim, label: l.planning_wishlistNotGetting),
                    ],
                  )
                : null,
            onTap: (w) => _open(w.url),
          ),
        ),
      ],
      // Private, so it reads as a note: the app's semantic container, grey
      // as the plan's how-it-works notes (owner 2026-12-08).
      Padding(
        // More room above it (owner 2026-12-08).
        padding: const EdgeInsets.only(top: Spacing.lg, bottom: Spacing.xs),
        child: Semantics(
          header: true,
          child: SemanticContainerWidget(
            key: const ValueKey('wish-ideas-header'),
            title: l.planning_wishlistIdeasTitle(partner),
            content: l.planning_wishlistIdeasPrivate,
            icon: Icons.lock_outline_rounded,
            iconColor: scheme.onSurfaceVariant,
            backgroundColor: Colors.grey.withValues(alpha: 0.1),
            borderColor: Colors.grey,
            textTheme: theme.textTheme,
          ),
        ),
      ),
      AnimatedKeyedColumn(
        // Settles in as the plan opens (owner 2026-12-08).
        cascadeIn: true,
        children: [
          for (final (i, d) in block.ideas.indexed)
            KeyedSubtree(
              key: ValueKey('idea-${d.id}'),
              // No line right under the Ideas box (owner 2026-12-08).
              child: _divided(first: i > 0, last: i == block.ideas.length - 1, _WishRow(
                name: d.text,
                mostWanted: false,
                priceMinor: d.amountMinor,
                currency: currency,
                notes: d.notes,
                url: d.url,
                onTap: () => showWishIdeaEditor(context, ref,
                    args: args, block: block, idea: d, currency: currency, partner: partner),
                trailing: GlassMenuButton<_IdeaMenu>(
                  tooltip: l.planning_wishlistIdeaOptions,
                  onSelected: (m) => switch (m) {
                    _IdeaMenu.edit => showWishIdeaEditor(context, ref,
                        args: args, block: block, idea: d, currency: currency, partner: partner),
                    _IdeaMenu.delete => _deleteIdea(context, ref, d),
                  },
                  itemBuilder: (_) => [
                    GlassMenuItem(value: _IdeaMenu.edit, label: l.planning_wishlistEdit),
                    GlassMenuItem(value: _IdeaMenu.delete, label: l.planning_wishlistRemove, destructive: true),
                  ],
                ),
              )),
            ),
        ],
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          icon: const Icon(Icons.lightbulb_outline_rounded),
          label: Text(l.planning_wishlistAddIdea),
          onPressed: () =>
              showWishIdeaEditor(context, ref, args: args, block: block, currency: currency, partner: partner),
        ),
      ),
      // A line under Add an idea, before the gifts total (owner 2026-12-08).
      if (block.giftsMinor > 0)
        const Padding(
          key: ValueKey('wish-gifts-divider'),
          padding: EdgeInsets.symmetric(vertical: Spacing.xs),
          child: AppDivider(),
        ),
      if (block.giftsMinor > 0)
        Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: Text(
            l.planning_wishlistGiftsTotal(partner, formatPlanningMoney(block.giftsMinor, currency)),
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

/// A wish or idea row with a divider above it, and the section's last one
/// a divider below too (owner 2026-12-07): lines above, between and below.
/// Inside the row's keyed slot, so a line moves with its row.
/// [first] false drops the line above (a row right under a boxed header).
Widget _divided(Widget row, {required bool last, bool first = true}) {
  const line = Padding(padding: EdgeInsets.symmetric(vertical: Spacing.xs), child: AppDivider());
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [if (first) line, row, if (last) line],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md, bottom: Spacing.xs),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.text, required this.onDismiss});
  final String text;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: Spacing.sm),
      padding: const EdgeInsetsDirectional.only(start: Spacing.sm),
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadiusTokens.smAll),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 18, color: scheme.onSecondaryContainer),
          const Gap(Spacing.sm),
          Expanded(child: Text(text, style: TextStyle(color: scheme.onSecondaryContainer))),
          IconButton(tooltip: AppLocalizations.of(context)!.planning_wishlistDismiss, icon: const Icon(Icons.close_rounded), onPressed: onDismiss),
        ],
      ),
    );
  }
}

/// One wish or idea: picture (when its link has one), name, Most wanted,
/// price, notes and the link's host; [actions] wrap below, so long names,
/// large text and right-to-left all fit.
class _WishRow extends StatelessWidget {
  const _WishRow({
    required this.name,
    required this.mostWanted,
    required this.priceMinor,
    required this.currency,
    required this.notes,
    required this.url,
    this.preview,
    this.actions,
    this.trailing,
    this.onTap,
  });

  final String name;
  final bool mostWanted;
  final int? priceMinor;
  final String currency;
  final String? notes;
  final String? url;
  final PlanningLinkPreview? preview;
  final Widget? actions;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final image = preview != null && preview!.isOk ? preview!.imagePath : null;
    final host = url == null ? null : (preview?.isOk == true ? preview!.host : null) ?? Uri.tryParse(url!)?.host;
    final hasLink = host != null && host.isNotEmpty;
    return InkWell(
      borderRadius: BorderRadiusTokens.smAll,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (image != null) ...[
                  SizedBox(width: 48, height: 48, child: PlanningPreviewImage(path: image, aspectRatio: 1)),
                  const Gap(Spacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(child: Text(name, style: theme.textTheme.bodyLarge)),
                          if (mostWanted) ...[
                            const Gap(Spacing.xs),
                            Icon(Icons.star_rounded, size: 18, color: scheme.tertiary, semanticLabel: AppLocalizations.of(context)!.planning_wishlistMostWanted),
                          ],
                        ],
                      ),
                      if (priceMinor != null)
                        Text(formatPlanningMoney(priceMinor!, currency),
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                      if (notes != null && notes!.isNotEmpty)
                        Text(notes!, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            // The link and the action share one line, at both ends, the
            // card's full width under the menu too (owner 2026-12-08).
            if (hasLink || actions != null)
              Row(
                children: [
                  if (hasLink)
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.link_rounded, size: 14, color: scheme.primary),
                          const Gap(Spacing.xs),
                          Flexible(
                            child: Text(host, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(color: scheme.primary)),
                          ),
                        ],
                      ),
                    )
                  else
                    const Spacer(),
                  if (actions != null) ...[
                    const Gap(Spacing.sm),
                    // Wraps at large text rather than running off the card.
                    Flexible(
                      child: Align(alignment: AlignmentDirectional.centerEnd, child: actions!),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// lib/features/timeline/presentation/widgets/moment_card.dart

import 'package:attune/core/ui/glass/glass_menu.dart';
import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/features/timeline/data/models/timeline_event_model.dart';
import 'package:attune/features/timeline/presentation/providers/timeline_providers.dart';
import 'package:attune/features/timeline/presentation/widgets/calendar_day_indicators.dart';
import 'package:attune/features/together/presentation/widgets/together_item_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

class MomentCard extends ConsumerStatefulWidget {
  final TimelineEventModel event;
  final String currentUserId;
  final DateTime currentMonth;

  /// Shown as "Logged by: …" on the partner's moments.
  final String? partnerName;

  const MomentCard({
    super.key,
    required this.event,
    required this.currentUserId,
    required this.currentMonth,
    this.partnerName,
  });

  @override
  ConsumerState<MomentCard> createState() => _MomentCardState();
}

class _MomentCardState extends ConsumerState<MomentCard> {
  bool _isDeleting = false;

  bool get _isOwnEvent => widget.event.loggedBy == widget.currentUserId;

  /// Edits in the same sheet a moment is logged in (shared with the
  /// calendar's moment rows).
  Future<void> _editMoment() async {
    final saved = await editMoment(context, widget.event);
    if (saved == true && mounted) {
      ref.invalidate(timelineEventsProvider(widget.currentMonth));
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final deleted = await deleteMoment(
      context,
      ref,
      widget.event.id,
      onStart: () => setState(() => _isDeleting = true),
    );
    if (!mounted) return;
    setState(() => _isDeleting = false);
    if (deleted) ref.invalidate(timelineEventsProvider(widget.currentMonth));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final eventColor = widget.event.eventTypeColor(colorScheme);

    final formattedDate = DateFormat(
      'MMM d, yyyy',
    ).format(widget.event.occurredAt);
    final loggedByName =
        _isOwnEvent
            ? AppLocalizations.of(context)!.timeline_you
            : widget.partnerName ?? AppLocalizations.of(context)!.timeline_partner;

    return Container(
      margin: EdgeInsets.only(bottom: Spacing.md.h),
      padding: EdgeInsets.all(Spacing.md.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(BorderRadiusTokens.md.r),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: dot + type + date + menu
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: eventColor,
                ),
              ),
              Gap(Spacing.sm.w),
              Text(
                widget.event.isWin
                    ? AppLocalizations.of(context)!.timeline_typeWin
                    : calendarEventTypeLabel(
                      AppLocalizations.of(context)!,
                      widget.event.eventType,
                    ),
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: eventColor,
                ),
              ),
              const Spacer(),
              // Shrinks before the row overflows on narrow phones.
              Flexible(
                child: Text(
                  formattedDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
              ),
              if (_isOwnEvent && !_isDeleting)
                GlassMenuButton<String>(
                  icon: Icon(
                    Icons.more_horiz,
                    size: 18,
                    color: IconTheme.of(context).color,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editMoment();
                    } else if (value == 'delete') {
                      _showDeleteConfirmation();
                    }
                  },
                  itemBuilder:
                      (context) => [
                        GlassMenuItem(value: 'edit', label: AppLocalizations.of(context)!.timeline_edit),
                        GlassMenuItem(value: 'delete', label: AppLocalizations.of(context)!.timeline_delete, destructive: true),
                      ],
                ),
              if (_isDeleting)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          if (widget.event.isPrivate && _isOwnEvent)
            Padding(
              padding: EdgeInsets.only(top: Spacing.xs.h),
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                  Gap(Spacing.xs.w),
                  Flexible(
                    child: Text(
                    AppLocalizations.of(context)!.timeline_onlyYou,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  ),
                ],
              ),
            ),
          Gap(Spacing.sm.h),
          // Title
          Text(
            widget.event.title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          // Note (if exists)
          if (widget.event.note != null && widget.event.note!.isNotEmpty) ...[
            Gap(Spacing.sm.h),
            Text(widget.event.note!, style: textTheme.bodyMedium),
          ],
          // Mood bar (if exists)
          if (widget.event.moodScore != null) ...[
            Gap(Spacing.md.h),
            Row(
              children: [
                Text(AppLocalizations.of(context)!.timeline_mood, style: textTheme.bodySmall),
                Gap(Spacing.sm.w),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      BorderRadiusTokens.sm.r,
                    ),
                    child: LinearProgressIndicator(
                      value: widget.event.moodScore! / 10,
                      minHeight: 6,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      color: eventColor,
                    ),
                  ),
                ),
                Gap(Spacing.sm.w),
                Text(
                  '${widget.event.moodScore}/10',
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          Gap(Spacing.sm.h),
          // Logged by
          Text(
            AppLocalizations.of(context)!.timeline_loggedBy(loggedByName),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.5),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

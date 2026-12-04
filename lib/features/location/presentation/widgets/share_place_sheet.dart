import 'package:attune/core/widgets/dismiss_keyboard_on_tap.dart';
import 'dart:async';

import 'package:attune/core/utils/exports/export_screens.dart';
import 'package:attune/core/widgets/bottom_sheet_header.dart';
import 'package:attune/core/utils/location/models/parsed_address.dart';
import 'package:attune/features/location/presentation/providers/presence_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

/// Share where you are, with a note.
///
/// The label is EDITABLE and pre-filled, not fixed to what the geocoder
/// returned. "At the hairdresser" is what a partner wants to read; "12
/// Oak Street" is what the API knows. Letting the user write it also
/// means they choose the precision of what they say, which is the whole
/// principle of this feature applied to one field.
class SharePlaceSheet extends ConsumerStatefulWidget {
  const SharePlaceSheet({super.key, required this.relationshipId});

  final String relationshipId;

  @override
  ConsumerState<SharePlaceSheet> createState() => _SharePlaceSheetState();
}

class _SharePlaceSheetState extends ConsumerState<SharePlaceSheet> {
  final _labelController = TextEditingController();
  final _noteController = TextEditingController();

  ParsedAddress? _place;
  bool _loading = true;
  bool _sending = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    unawaited(_resolvePlace());
  }

  @override
  void dispose() {
    _labelController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _resolvePlace() async {
    final place = await ref.read(presenceRepositoryProvider).currentPlace();
    if (!mounted) return;
    setState(() {
      _place = place;
      _loading = false;
      // Pre-filled with the neighbourhood rather than the street: a
      // starting point the user edits, not an address the app publishes
      // on their behalf.
      _labelController.text = place?.city ?? '';
    });
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _photoPath = picked.path);
  }

  Future<void> _send() async {
    final label = _labelController.text.trim();
    if (label.isEmpty || _sending) return;

    setState(() => _sending = true);
    final ok = await ref
        .read(presenceRepositoryProvider)
        .postPlaceUpdate(
          relationshipId: widget.relationshipId,
          label: label,
          note:
              _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
          latitude: _place?.latitude,
          longitude: _place?.longitude,
          city: _place?.city,
          country: _place?.country,
        );

    if (!mounted) return;
    if (ok) {
      // The photo goes through the ordinary image pipeline with the
      // place as its caption, rather than being bolted onto the place
      // card: that pipeline already strips EXIF (chat spec 8.1), which
      // matters more here than anywhere else in the app. A photo taken
      // at the place would otherwise carry its exact coordinates past
      // every coarsening decision this feature makes.
      Navigator.of(context).pop(_photoPath);
    } else {
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share that. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // A tap outside the fields puts the keyboard away.
    return DismissKeyboardOnTap(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Spacing.lg.w,
          Spacing.md.h,
          Spacing.lg.w,
          MediaQuery.of(context).viewInsets.bottom + Spacing.lg.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BottomSheetHeader(title: 'Share where you are'),
            Gap(Spacing.sm.h),
            Text(
              'Only what you write here is shared.',
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Gap(Spacing.lg.h),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              AppTextFormField(
                controller: _labelController,
                autofocus: true,
                fitContent: true,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                label: 'Where are you?',
                semanticsLabel: 'Where are you?',
                hintText: 'At the coffee shop',
                maxLength: 120,
              ),
              Gap(Spacing.sm.h),
              AppTextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                label: 'Add a note (optional)',
                semanticsLabel: 'Add a note (optional)',
                hintText: 'Thinking of you',
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                maxLength: 500,
                maxLines: 2,
              ),
              Gap(Spacing.lg.h),
              TextButton.icon(
                onPressed: _sending ? null : _pickPhoto,
                icon: Icon(
                  _photoPath == null
                      ? Icons.add_photo_alternate_outlined
                      : Icons.check_rounded,
                ),
                label: Text(_photoPath == null ? 'Add a photo' : 'Photo added'),
              ),
              Gap(Spacing.sm.h),
              AppButton(
                label: _sending ? 'Sharing…' : 'Share',
                onPressed: _sending ? null : _send,
                size: ButtonSize.medium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

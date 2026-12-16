import 'package:attune/core/contacts/contact_card.dart';
import 'package:flutter/material.dart';

/// A contact's initials in a tinted circle: the one avatar for a contact
/// card (chat bubble, actions sheet, Planning rows). Decorative: the name
/// beside it is what screen readers read.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({super.key, required this.card, this.size = 44});

  final ContactCard card;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Text(
          card.initials,
          style: TextStyle(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
            fontSize: size * 0.38,
          ),
        ),
      ),
    );
  }
}

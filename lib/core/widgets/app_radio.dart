import 'package:flutter/material.dart';

/// A small, thin radio (owner 2026-11-27): the ring 1.5 wide, the dot in
/// the app's green when picked.
class AppRadio extends StatelessWidget {
  const AppRadio({super.key, required this.selected, required this.duration});

  final bool selected;
  final Duration duration;

  static const double _size = 18;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ring = selected ? colorScheme.primary : colorScheme.outline;
    return AnimatedContainer(
      duration: duration,
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 1.5),
      ),
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        width: selected ? _size / 2 : 0,
        height: selected ? _size / 2 : 0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

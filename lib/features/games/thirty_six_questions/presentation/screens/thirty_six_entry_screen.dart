import 'package:attune/features/games/thirty_six_questions/presentation/widgets/thirty_six_game_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The old way into 36 Questions: now only a door to its landing page.
///
/// It used to create a journey and send an invitation as it opened, with
/// no question asked. Nothing in the app reaches it any more, but a stale
/// link would; it replaces itself with the landing page instead, so Back
/// does not return to it, and creates nothing.
class ThirtySixEntryScreen extends StatefulWidget {
  const ThirtySixEntryScreen({super.key});

  @override
  State<ThirtySixEntryScreen> createState() => _ThirtySixEntryScreenState();
}

class _ThirtySixEntryScreenState extends State<ThirtySixEntryScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame: a route cannot be replaced while it is being
    // built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.pushReplacementNamed(
        'gameLanding',
        pathParameters: const {'gameType': '36_questions'},
      );
    });
  }

  @override
  Widget build(BuildContext context) => const ThirtySixLoadingScreen();
}

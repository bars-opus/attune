// The Pool lab, on its own:
//
//   flutter run -t lib/features/games/pool/lab/pool_lab_main.dart
//
// No server, no account, no route in the app.
import 'package:attune/core/providers/shared_prefs_provider.dart';
import 'package:attune/features/games/platform/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pool_lab_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        title: 'Pool lab', // i18n-ignore
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: GameTheme.ground,
        ),
        home: const PoolLabScreen(),
      ),
    ),
  );
}

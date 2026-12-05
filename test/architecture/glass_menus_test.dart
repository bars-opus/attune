// Owner 2026-12-04: every menu and dropdown in the app is liquid glass
// (GlassMenuButton for ⋮ menus, GlassSelect for picking a value). The old
// Material ones left are in places not changed from here; a new one fails
// until it uses the glass kit or joins the list.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no Material menu or dropdown outside Games, Opinions and the console', () {
    final old = RegExp(
      r'(?<![A-Za-z_])(?:PopupMenuButton|DropdownButton|DropdownButtonFormField|DropdownMenu|MenuAnchor)\s*(?:<[^>]*>)?\(|(?<![A-Za-z_])showMenu\s*(?:<[^>]*>)?\(',
    );
    final found = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final p = f.path;
      if (!p.endsWith('.dart')) continue;
      // Games and Opinions are not changed from here (owner's standing
      // rule); the moderation console is its own web app.
      if (p.startsWith('lib/features/games/') ||
          p.startsWith('lib/features/opinions/') ||
          p.startsWith('lib/console/')) {
        continue;
      }
      final lines = f.readAsLinesSync().where((l) => !l.trimLeft().startsWith('//'));
      if (lines.any(old.hasMatch)) found.add(p);
    }
    expect(found, isEmpty);
  });
}

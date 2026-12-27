import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeniusacademy/core/theme.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  // Kartu skor, baris "saya" di peringkat, dan avatar memakai primaryContainer.
  for (final mode in Brightness.values) {
    test('teks di atas primaryContainer terbaca (${mode.name})', () {
      final s = buildTheme(mode).colorScheme;
      expect(_contrast(s.onSurface, s.primaryContainer), greaterThanOrEqualTo(4.5));
      expect(_contrast(s.onPrimaryContainer, s.primaryContainer), greaterThanOrEqualTo(4.5));
    });
  }
}

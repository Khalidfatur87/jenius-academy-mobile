import 'package:material_ui/material_ui.dart';

/// Pusat konfigurasi aplikasi, padanan `src/config/site.ts` di website.
abstract final class AppConfig {
  static const name = 'JeniusAcademy';

  /// Warna brand, sama dengan `siteConfig.colors`.
  static const primary = Color(0xFF2B93A8);
  static const accent = Color(0xFF6A6BBD);

  /// Latar layar (abu-biru lembut) agar kartu putih tampak menonjol.
  static const background = Color(0xFFF3F6FA);

  /// Font brand, sama dengan website (aset di assets/fonts).
  static const font = 'Poppins';

  /// Warna cadangan per jenjang, sama dengan kolom `levels.color` di database.
  static const levelColors = {
    'sd': Color(0xFF22C55E),
    'smp': Color(0xFF0085FF),
    'sma': Color(0xFF8B5CF6),
    'utbk': Color(0xFFF97316),
  };

  static Color levelColor(String? id) => levelColors[id] ?? primary;

  static const defaultLocale = Locale('id');
  static const locales = [Locale('id'), Locale('en')];

  /// Saklar fitur.
  /// Tutor AI butuh API berbayar (Anthropic), jadi dimatikan di versi gratis.
  static const tutorAi = false;
}

/// "#22C55E" → Color; null jika kosong/tidak valid.
Color? colorFromHex(String? hex) {
  if (hex == null) return null;
  final h = hex.replaceFirst('#', '');
  if (h.length != 6) return null;
  final v = int.tryParse(h, radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

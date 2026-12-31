import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/env.dart';
import '../core/providers.dart';
import '../l10n/app_localizations.dart';

/// Membuka alamat di browser; diganti di tes.
final openInBrowserProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

/// Halaman bayar jenjang di website; jenjang belum diketahui → daftar harga.
Uri subscribeUrl(String locale, String? levelId) => Uri.parse(
  '${Env.siteUrl}/$locale/${levelId == null ? 'pricing' : 'checkout/$levelId'}',
);

/// Buka halaman bayar; tampilkan pesan bila browser tidak bisa dibuka.
Future<bool> openSubscribe(BuildContext context, WidgetRef ref, String? levelId) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).subscribeOpenFailed;
  final url = subscribeUrl(ref.read(localeProvider).languageCode, levelId);
  var ok = false;
  try {
    ok = await ref.read(openInBrowserProvider)(url);
  } catch (_) {
    // Dilaporkan lewat pesan di bawah.
  }
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
  return ok;
}

/// Tombol "Berlangganan di website". Pembayaran terjadi di website; saat
/// pengguna kembali ke aplikasi, [onReturn] dipanggil untuk memeriksa akses lagi.
class SubscribeButton extends ConsumerStatefulWidget {
  const SubscribeButton({super.key, required this.levelId, required this.onReturn});

  final String? levelId;
  final VoidCallback onReturn;

  @override
  ConsumerState<SubscribeButton> createState() => _SubscribeButtonState();
}

class _SubscribeButtonState extends ConsumerState<SubscribeButton> {
  late final AppLifecycleListener _lifecycle;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () {
      if (!_opened) return;
      _opened = false;
      widget.onReturn();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    _opened = true;
    if (!await openSubscribe(context, ref, widget.levelId)) _opened = false;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          onPressed: _open,
          icon: const Icon(Icons.open_in_new),
          label: Text(t.subscribeOnWebsite),
        ),
        const SizedBox(height: 8),
        Text(
          t.subscribeSameAccount,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

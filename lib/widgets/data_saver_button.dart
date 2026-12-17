import 'package:flutter/material.dart';
import '../services/services.dart';

class DataSaverButton extends StatelessWidget {
  const DataSaverButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: net,
      builder: (context, _) => IconButton(
        tooltip: 'Hemat data',
        icon: Icon(
          net.offline
              ? Icons.cloud_off_rounded
              : (net.saving ? Icons.data_saver_on_rounded : Icons.wifi_rounded),
          color: net.saving ? Theme.of(context).colorScheme.tertiary : null,
        ),
        onPressed: () => showModalBottomSheet(
          context: context,
          showDragHandle: true,
          builder: (_) => const _SaverSheet(),
        ),
      ),
    );
  }
}

class _SaverSheet extends StatelessWidget {
  const _SaverSheet();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: net,
      builder: (context, _) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.signal_cellular_alt_rounded),
                title: const Text('Koneksi saat ini'),
                subtitle: Text(net.statusText),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.data_saver_on_rounded),
                title: const Text('Hemat data'),
                subtitle: Text(net.onMobile
                    ? 'Aktif otomatis karena kamu memakai data seluler.'
                    : 'Selalu aktif, walau memakai Wi-Fi.'),
                value: net.saving,
                onChanged: net.onMobile ? null : net.setSaver,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Mode hemat data: daftar lagu lebih pendek (15 lagu), antrean hanya 5 lagu ke depan, dan lagu Jamendo diputar di 96 kbps. Lagu dan cover yang sudah diputar disimpan di cache, jadi putar ulang tidak memakai kuota.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

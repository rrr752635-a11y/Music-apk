import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/music_source.dart';
import '../services/services.dart';
import '../widgets/data_saver_button.dart';
import '../widgets/track_list_view.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  Future<List<Track>>? _future;

  static const _ideas = [
    'Lo-fi',
    'Pop',
    'Acoustic',
    'Chill',
    'Jazz',
    'Rock',
    'Indonesia',
    'Piano',
  ];

  /// Cari di semua sumber sekaligus lalu gabungkan selang-seling.
  /// Kalau salah satu sumber gagal, hasil dari sumber lain tetap dipakai.
  Future<List<Track>> _searchAll(String query) async {
    var failures = 0;
    final lists = await Future.wait(sources.map((s) async {
      try {
        final r = await s.search(query,
            limit: net.listLimit * 2, lowData: net.saving);
        return cleanTracks(r, minSec: 60, maxSec: 600);
      } catch (_) {
        failures++;
        return <Track>[];
      }
    }));
    if (failures == sources.length) throw Exception('semua sumber gagal');
    final merged = <Track>[];
    final longest = lists.fold<int>(0, (m, l) => l.length > m ? l.length : m);
    for (var i = 0; i < longest; i++) {
      for (final l in lists) {
        if (i < l.length) merged.add(l[i]);
      }
    }
    return merged.take(net.listLimit * 2).toList();
  }

  void _submit(String q) {
    final query = q.trim();
    if (query.isEmpty) return;
    _controller.text = query;
    FocusScope.of(context).unfocus();
    setState(() => _future = _searchAll(query));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _message(IconData icon, String text) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(text),
          ],
        ),
      );

  Widget _ideasView() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Coba cari', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in _ideas)
                ActionChip(label: Text(i), onPressed: () => _submit(i)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Pencarian memakai Audius dan Jamendo sekaligus. Lagu hits dunia tidak tersedia lengkap dan gratis di sumber terbuka mana pun, jadi hasilnya berupa musik independen dan Creative Commons.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Cari', style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: false,
        actions: const [DataSaverButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              controller: _controller,
              hintText: 'Judul lagu atau artis',
              leading: const Icon(Icons.search_rounded),
              elevation: const WidgetStatePropertyAll(0),
              textInputAction: TextInputAction.search,
              onSubmitted: _submit,
              trailing: [
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _controller.clear();
                    setState(() => _future = null);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _future == null
                ? _ideasView()
                : FutureBuilder<List<Track>>(
                    future: _future,
                    builder: (context, snap) {
                      if (snap.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snap.hasError) {
                        return _message(Icons.cloud_off_rounded,
                            'Pencarian gagal. Cek koneksi lalu coba lagi.');
                      }
                      final tracks = snap.data ?? [];
                      if (tracks.isEmpty) {
                        return _message(Icons.search_off_rounded,
                            'Lagu tidak ditemukan');
                      }
                      return TrackListView(tracks: tracks);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

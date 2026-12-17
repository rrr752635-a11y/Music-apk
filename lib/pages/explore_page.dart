import 'dart:math';
import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/music_source.dart';
import '../services/services.dart';
import '../widgets/data_saver_button.dart';
import '../widgets/track_list_view.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  int _source = 0;
  Genre _genre = genres.first;
  String _period = 'week';
  late Future<List<Track>> _future;
  bool _shuffling = false;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<List<Track>> _fetch({
    int? source,
    Genre? genre,
    String? period,
  }) async {
    final list = await sources[source ?? _source].popular(
      genre: genre ?? _genre,
      period: period ?? _period,
      limit: net.listLimit * 2,
      lowData: net.saving,
    );
    return cleanTracks(list).take(net.listLimit).toList();
  }

  void _reload() => setState(() => _future = _fetch());

  Future<void> _refresh() async {
    final f = _fetch();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {}
  }

  /// Pilih genre dan periode acak, acak urutan lagu, lalu langsung putar.
  Future<void> _playRandom() async {
    if (_shuffling) return;
    setState(() => _shuffling = true);
    try {
      final genre = genres[1 + _random.nextInt(genres.length - 1)];
      const periods = ['week', 'month', 'allTime'];
      final period = periods[_random.nextInt(periods.length)];
      final list = await _fetch(genre: genre, period: period);
      if (list.isEmpty) throw Exception('kosong');
      list.shuffle(_random);
      await playerSvc.playQueue(list, 0, saving: net.saving);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Memutar acak: ${genre.label}'),
            duration: const Duration(seconds: 2)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Gagal memuat lagu acak. Coba lagi.')));
      }
    } finally {
      if (mounted) setState(() => _shuffling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: false,
        actions: const [DataSaverButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (var i = 0; i < sources.length; i++)
                        ButtonSegment(value: i, label: Text(sources[i].name)),
                    ],
                    selected: {_source},
                    onSelectionChanged: (s) {
                      _source = s.first;
                      _reload();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _shuffling ? null : _playRandom,
                  icon: _shuffling
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.shuffle_rounded),
                  label: const Text('Acak'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: genres.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(genres[i].label),
                selected: _genre == genres[i],
                onSelected: (_) {
                  _genre = genres[i];
                  _reload();
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'week', label: Text('Minggu ini')),
                ButtonSegment(value: 'month', label: Text('Bulan ini')),
                ButtonSegment(value: 'allTime', label: Text('Sepanjang masa')),
              ],
              selected: {_period},
              onSelectionChanged: (s) {
                _period = s.first;
                _reload();
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: FutureBuilder<List<Track>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return ListView(children: [
                      const SizedBox(height: 80),
                      const Icon(Icons.cloud_off_rounded, size: 48),
                      const SizedBox(height: 12),
                      const Center(child: Text('Lagu gagal dimuat')),
                      const SizedBox(height: 12),
                      Center(
                        child: FilledButton.tonal(
                            onPressed: _reload,
                            child: const Text('Coba lagi')),
                      ),
                    ]);
                  }
                  final tracks = snap.data ?? [];
                  if (tracks.isEmpty) {
                    return ListView(children: const [
                      SizedBox(height: 80),
                      Icon(Icons.library_music_rounded, size: 48),
                      SizedBox(height: 12),
                      Center(child: Text('Belum ada lagu untuk pilihan ini')),
                    ]);
                  }
                  return TrackListView(tracks: tracks);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

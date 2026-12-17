import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'services/audius_service.dart';

void main() => runApp(const MusicApp());

class MusicApp extends StatelessWidget {
  const MusicApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Music apk',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple, brightness: Brightness.dark),
        ),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _audius = AudiusService();
  final _player = AudioPlayer();
  final _search = TextEditingController();

  List<Track> _tracks = [];
  Track? _current;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load(() => _audius.trending());
  }

  Future<void> _load(Future<List<Track>> Function() fn) async {
    setState(() => _loading = true);
    try {
      _tracks = await fn();
    } catch (_) {
      _tracks = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _play(Track t) async {
    setState(() => _current = t);
    await _player.setUrl(t.streamUrl);
    _player.play();
  }

  @override
  void dispose() {
    _player.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Music apk')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Cari lagu di Audius',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: (q) => q.trim().isEmpty
                  ? _load(() => _audius.trending())
                  : _load(() => _audius.search(q)),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _tracks.length,
                    itemBuilder: (_, i) {
                      final t = _tracks[i];
                      return ListTile(
                        leading: t.artwork == null
                            ? const Icon(Icons.music_note)
                            : Image.network(t.artwork!,
                                width: 48, height: 48, fit: BoxFit.cover),
                        title: Text(t.title, maxLines: 1),
                        subtitle: Text(t.artist, maxLines: 1),
                        selected: _current?.id == t.id,
                        onTap: () => _play(t),
                      );
                    },
                  ),
          ),
          if (_current != null)
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: ListTile(
                title: Text(_current!.title, maxLines: 1),
                subtitle: Text(_current!.artist, maxLines: 1),
                trailing: StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (_, snap) {
                    final playing = snap.data?.playing ?? false;
                    return IconButton(
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                      onPressed: playing ? _player.pause : _player.play,
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

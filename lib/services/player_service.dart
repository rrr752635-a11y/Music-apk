import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/track.dart';

class PlayerService extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();
  List<Track> queue = [];
  int index = 0;
  String? error;

  Track? get current =>
      (queue.isEmpty || index >= queue.length) ? null : queue[index];

  PlayerService() {
    player.currentIndexStream.listen((i) {
      if (i != null && i != index && i < queue.length) {
        index = i;
        notifyListeners();
      }
    });
    player.playbackEventStream.listen((_) {}, onError: (Object e, StackTrace s) {
      error = 'Lagu gagal dimuat. Cek koneksi lalu coba lagi.';
      notifyListeners();
    });
  }

  /// Mode hemat data: hanya masukkan lagu terpilih dan beberapa lagu berikutnya.
  /// Semua lagu disimpan di cache saat diputar, jadi putar ulang tidak memakai kuota.
  Future<void> playQueue(List<Track> tracks, int start,
      {required bool saving}) async {
    error = null;
    final list = saving ? tracks.skip(start).take(5).toList() : tracks;
    queue = list;
    index = saving ? 0 : start;
    notifyListeners();
    try {
      await player.setAudioSource(
        ConcatenatingAudioSource(
          useLazyPreparation: true,
          children: list
              .map((t) => LockCachingAudioSource(Uri.parse(t.audioUrl)))
              .toList(),
        ),
        initialIndex: index,
      );
      player.play();
    } catch (_) {
      error = 'Lagu gagal dimuat. Cek koneksi lalu coba lagi.';
      notifyListeners();
    }
  }

  void toggle() => player.playing ? player.pause() : player.play();
  void next() => player.seekToNext();
  void previous() => player.seekToPrevious();
}

import '../models/track.dart';

class Genre {
  final String label;
  final String? audius;
  final String? jamendo;
  const Genre(this.label, {this.audius, this.jamendo});
}

const genres = <Genre>[
  Genre('Semua'),
  Genre('Pop', audius: 'Pop', jamendo: 'pop'),
  Genre('Elektronik', audius: 'Electronic', jamendo: 'electronic'),
  Genre('Hip-hop', audius: 'Hip-Hop/Rap', jamendo: 'hiphop'),
  Genre('Rock', audius: 'Rock', jamendo: 'rock'),
  Genre('Jazz', audius: 'Jazz', jamendo: 'jazz'),
  Genre('Ambient', audius: 'Ambient', jamendo: 'ambient'),
  Genre('Reggae', audius: 'Reggae', jamendo: 'reggae'),
  Genre('Folk', audius: 'Folk', jamendo: 'folk'),
  Genre('Klasik', audius: 'Classical', jamendo: 'classical'),
  Genre('Metal', audius: 'Metal', jamendo: 'metal'),
  Genre('Blues', audius: 'Blues', jamendo: 'blues'),
];

/// period: 'week', 'month', atau 'allTime'.
abstract class MusicSource {
  String get name;

  Future<List<Track>> popular({
    Genre? genre,
    String period = 'week',
    int limit = 30,
    bool lowData = false,
  });

  Future<List<Track>> search(String query,
      {int limit = 30, bool lowData = false});
}

const _blockedGenres = {
  'Podcasts',
  'Spoken Word',
  'Comedy',
  'Audiobooks',
  'Kids',
};

/// Membuang potongan pendek, mix panjang, podcast, tanpa cover, dan duplikat.
List<Track> cleanTracks(List<Track> input,
    {int minSec = 100, int maxSec = 480}) {
  final seen = <String>{};
  final out = <Track>[];
  for (final t in input) {
    if (t.durationSec < minSec || t.durationSec > maxSec) continue;
    if (t.artSmall == null) continue;
    if (t.genre != null && _blockedGenres.contains(t.genre)) continue;
    if (t.title.trim().length < 2) continue;
    final key = '${t.title.toLowerCase()}|${t.artist.toLowerCase()}';
    if (!seen.add(key)) continue;
    out.add(t);
  }
  return out;
}

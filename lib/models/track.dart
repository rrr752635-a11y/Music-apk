class Track {
  final String id;
  final String title;
  final String artist;
  final String? artSmall;
  final String? artLarge;
  final int durationSec;
  final String audioUrl;
  final String? genre;
  final int plays;
  final String source;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioUrl,
    this.artSmall,
    this.artLarge,
    this.durationSec = 0,
    this.genre,
    this.plays = 0,
    this.source = 'audius',
  });

  factory Track.fromAudius(Map<String, dynamic> t) {
    final art = t['artwork'] as Map<String, dynamic>?;
    final user = t['user'] as Map<String, dynamic>?;
    final id = t['id'] as String;
    return Track(
      id: id,
      title: (t['title'] ?? '') as String,
      artist: (user?['name'] ?? '') as String,
      artSmall: art?['150x150'] as String?,
      artLarge: art?['480x480'] as String?,
      durationSec: (t['duration'] as num?)?.toInt() ?? 0,
      audioUrl: 'https://api.audius.co/v1/tracks/$id/stream?app_name=MusicApk',
      genre: t['genre'] as String?,
      plays: (t['play_count'] as num?)?.toInt() ?? 0,
      source: 'audius',
    );
  }

  factory Track.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    return Track(
      id: id,
      title: j['title'] as String,
      artist: j['artist'] as String,
      artSmall: j['artSmall'] as String?,
      artLarge: j['artLarge'] as String?,
      durationSec: (j['durationSec'] as num?)?.toInt() ?? 0,
      audioUrl: (j['audioUrl'] as String?) ??
          'https://api.audius.co/v1/tracks/$id/stream?app_name=MusicApk',
      genre: j['genre'] as String?,
      plays: (j['plays'] as num?)?.toInt() ?? 0,
      source: (j['source'] as String?) ?? 'audius',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'artSmall': artSmall,
        'artLarge': artLarge,
        'durationSec': durationSec,
        'audioUrl': audioUrl,
        'genre': genre,
        'plays': plays,
        'source': source,
      };
}

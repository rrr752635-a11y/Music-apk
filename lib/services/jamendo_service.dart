import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/track.dart';
import 'music_source.dart';

/// Jamendo API: musik Creative Commons, lagu full, urut popularitas.
/// Client ID dari aplikasi di https://devportal.jamendo.com.
/// Hanya Client ID yang dipakai di sini. Client Secret tidak dibutuhkan.
class JamendoService implements MusicSource {
  static const clientId = '600f4734';
  static const _host = 'api.jamendo.com';

  @override
  String get name => 'Jamendo';

  Future<List<Track>> _get(Map<String, String> params, bool lowData) async {
    final uri = Uri.https(_host, '/v3.0/tracks/', {
      'client_id': clientId,
      'format': 'json',
      // mp31 = 96 kbps (hemat data), mp32 = VBR kualitas lebih tinggi.
      'audioformat': lowData ? 'mp31' : 'mp32',
      'imagesize': '300',
      ...params,
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Jamendo membalas ${res.statusCode}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final headers = body['headers'] as Map<String, dynamic>?;
    if (headers?['status'] == 'failed') {
      throw Exception(headers?['error_message'] ?? 'Jamendo gagal');
    }
    final results = (body['results'] as List?) ?? [];
    final out = <Track>[];
    for (final e in results) {
      final t = e as Map<String, dynamic>;
      final audio = t['audio'] as String?;
      if (audio == null || audio.isEmpty) continue;
      final image = t['image'] as String?;
      out.add(Track(
        id: 'jam_${t['id']}',
        title: (t['name'] ?? '') as String,
        artist: (t['artist_name'] ?? '') as String,
        artSmall: image,
        artLarge: image,
        durationSec: (t['duration'] as num?)?.toInt() ?? 0,
        audioUrl: audio,
        source: 'jamendo',
      ));
    }
    return out;
  }

  @override
  Future<List<Track>> popular({
    Genre? genre,
    String period = 'week',
    int limit = 30,
    bool lowData = false,
  }) {
    final order = switch (period) {
      'month' => 'popularity_month',
      'allTime' => 'popularity_total',
      _ => 'popularity_week',
    };
    return _get({
      'limit': '${limit.clamp(1, 100)}',
      'order': order,
      if (genre?.jamendo != null) 'tags': genre!.jamendo!,
    }, lowData);
  }

  @override
  Future<List<Track>> search(String query,
      {int limit = 30, bool lowData = false}) {
    return _get({
      'limit': '${limit.clamp(1, 100)}',
      'search': query,
      'boost': 'popularity_month',
    }, lowData);
  }
}

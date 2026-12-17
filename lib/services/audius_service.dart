import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/track.dart';
import 'music_source.dart';

/// Audius API: gratis, tanpa API key, lagu full.
class AudiusService implements MusicSource {
  static const _host = 'api.audius.co';
  static const _app = 'MusicApk';

  @override
  String get name => 'Audius';

  Future<List<Track>> _get(String path, Map<String, String> params) async {
    final uri = Uri.https(_host, path, {...params, 'app_name': _app});
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Audius membalas ${res.statusCode}');
    }
    final data = jsonDecode(res.body)['data'] as List;
    return data
        .map((e) => Track.fromAudius(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Track>> popular({
    Genre? genre,
    String period = 'week',
    int limit = 30,
    bool lowData = false,
  }) =>
      _get('/v1/tracks/trending', {
        'limit': '${limit.clamp(1, 100)}',
        'time': period,
        if (genre?.audius != null) 'genre': genre!.audius!,
      });

  @override
  Future<List<Track>> search(String query,
      {int limit = 30, bool lowData = false}) async {
    final list = await _get('/v1/tracks/search', {
      'query': query,
      'limit': '${limit.clamp(1, 100)}',
    });
    // Buang lagu yang hampir tidak pernah diputar, kalau hasilnya masih cukup.
    final known = list.where((t) => t.plays >= 100).toList();
    return known.length >= 8 ? known : list;
  }
}

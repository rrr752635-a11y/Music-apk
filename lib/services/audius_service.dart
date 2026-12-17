import 'dart:convert';
import 'package:http/http.dart' as http;

class Track {
  final String id;
  final String title;
  final String artist;
  final String? artwork;
  final String streamUrl;

  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.streamUrl,
    this.artwork,
  });
}

/// Klien Audius API (gratis, lagu full dari artis independen).
class AudiusService {
  static const _appName = 'MusicApk';
  String? _host;

  Future<String> _getHost() async {
    if (_host != null) return _host!;
    final res = await http.get(Uri.parse('https://api.audius.co'));
    final hosts = (jsonDecode(res.body)['data'] as List).cast<String>();
    _host = hosts.first;
    return _host!;
  }

  Future<List<Track>> _parse(http.Response res, String host) async {
    final data = jsonDecode(res.body)['data'] as List;
    return data.map((t) {
      final art = t['artwork'] as Map<String, dynamic>?;
      return Track(
        id: t['id'],
        title: t['title'],
        artist: t['user']['name'],
        artwork: art?['480x480'],
        streamUrl: '$host/v1/tracks/${t['id']}/stream?app_name=$_appName',
      );
    }).toList();
  }

  Future<List<Track>> trending() async {
    final host = await _getHost();
    final res = await http
        .get(Uri.parse('$host/v1/tracks/trending?app_name=$_appName'));
    return _parse(res, host);
  }

  Future<List<Track>> search(String query) async {
    final host = await _getHost();
    final res = await http.get(Uri.parse(
        '$host/v1/tracks/search?query=${Uri.encodeQueryComponent(query)}&app_name=$_appName'));
    return _parse(res, host);
  }
}

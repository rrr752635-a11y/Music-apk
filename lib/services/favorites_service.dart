import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';

class FavoritesService extends ChangeNotifier {
  final List<Track> items = [];
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs?.getStringList('favorites') ?? [];
    for (final s in raw) {
      try {
        items.add(Track.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {}
    }
  }

  bool isFavorite(String id) => items.any((t) => t.id == id);

  Future<void> toggle(Track t) async {
    if (isFavorite(t.id)) {
      items.removeWhere((x) => x.id == t.id);
    } else {
      items.insert(0, t);
    }
    notifyListeners();
    await _prefs?.setStringList(
        'favorites', items.map((e) => jsonEncode(e.toJson())).toList());
  }
}

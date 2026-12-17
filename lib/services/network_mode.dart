import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mendeteksi jenis koneksi dan menentukan mode hemat data.
/// Hemat data aktif otomatis di data seluler, atau manual lewat saklar.
class NetworkMode extends ChangeNotifier {
  bool onMobile = false;
  bool offline = false;
  bool manualSaver = false;
  SharedPreferences? _prefs;

  bool get saving => manualSaver || onMobile;
  int get listLimit => saving ? 15 : 30;
  int get queueAhead => saving ? 5 : 30;

  String get statusText {
    if (offline) return 'Tidak ada koneksi';
    if (onMobile) return 'Data seluler';
    return 'Wi-Fi';
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    manualSaver = _prefs?.getBool('saver') ?? false;
    final connectivity = Connectivity();
    _apply(await connectivity.checkConnectivity());
    connectivity.onConnectivityChanged.listen(_apply);
  }

  void _apply(List<ConnectivityResult> r) {
    offline = r.every((e) => e == ConnectivityResult.none);
    onMobile = r.contains(ConnectivityResult.mobile) &&
        !r.contains(ConnectivityResult.wifi) &&
        !r.contains(ConnectivityResult.ethernet);
    notifyListeners();
  }

  Future<void> setSaver(bool v) async {
    manualSaver = v;
    await _prefs?.setBool('saver', v);
    notifyListeners();
  }
}

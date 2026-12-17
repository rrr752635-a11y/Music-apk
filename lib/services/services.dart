import 'audius_service.dart';
import 'favorites_service.dart';
import 'jamendo_service.dart';
import 'music_source.dart';
import 'network_mode.dart';
import 'player_service.dart';

final audius = AudiusService();
final jamendo = JamendoService();
final List<MusicSource> sources = [audius, jamendo];
final net = NetworkMode();
final favorites = FavoritesService();
final playerSvc = PlayerService();

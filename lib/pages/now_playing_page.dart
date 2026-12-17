import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../services/services.dart';
import '../widgets/artwork.dart';

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({super.key});

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  Duration? _drag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: Listenable.merge([playerSvc, favorites, net]),
      builder: (context, _) {
        final t = playerSvc.current;
        if (t == null) {
          return const Scaffold(body: Center(child: Text('Belum ada lagu')));
        }
        final fav = favorites.isFavorite(t.id);
        final width = MediaQuery.of(context).size.width - 56;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Sedang diputar'),
            centerTitle: true,
            actions: const [SizedBox(width: 48)],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
              child: Column(
                children: [
                  const Spacer(),
                  Artwork(
                    url: net.saving ? t.artSmall : t.artLarge,
                    size: width,
                    radius: 24,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(t.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(color: scheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 28,
                        tooltip: 'Favorit',
                        icon: Icon(
                            fav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: fav ? scheme.primary : null),
                        onPressed: () => favorites.toggle(t),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<Duration?>(
                    stream: playerSvc.player.durationStream,
                    builder: (_, ds) {
                      final total =
                          ds.data ?? Duration(seconds: t.durationSec);
                      final maxMs =
                          math.max(1.0, total.inMilliseconds.toDouble());
                      return StreamBuilder<Duration>(
                        stream: playerSvc.player.positionStream,
                        builder: (_, ps) {
                          final pos = _drag ?? ps.data ?? Duration.zero;
                          final value = pos.inMilliseconds
                              .toDouble()
                              .clamp(0.0, maxMs)
                              .toDouble();
                          return Column(
                            children: [
                              Slider(
                                value: value,
                                max: maxMs,
                                onChanged: (v) => setState(() =>
                                    _drag = Duration(milliseconds: v.round())),
                                onChangeEnd: (v) {
                                  playerSvc.player
                                      .seek(Duration(milliseconds: v.round()));
                                  setState(() => _drag = null);
                                },
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(fmtDuration(pos),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                    Text(fmtDuration(total),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 40,
                        icon: const Icon(Icons.skip_previous_rounded),
                        onPressed: playerSvc.previous,
                      ),
                      const SizedBox(width: 12),
                      StreamBuilder<PlayerState>(
                        stream: playerSvc.player.playerStateStream,
                        builder: (_, snap) {
                          final state = snap.data;
                          final busy = state?.processingState ==
                                  ProcessingState.loading ||
                              state?.processingState ==
                                  ProcessingState.buffering;
                          final playing = state?.playing ?? false;
                          if (busy) {
                            return const SizedBox(
                              width: 72,
                              height: 72,
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(strokeWidth: 3),
                              ),
                            );
                          }
                          return IconButton.filled(
                            iconSize: 40,
                            padding: const EdgeInsets.all(16),
                            icon: Icon(playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded),
                            onPressed: playerSvc.toggle,
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        iconSize: 40,
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: playerSvc.next,
                      ),
                    ],
                  ),
                  if (playerSvc.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(playerSvc.error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.error)),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../pages/now_playing_page.dart';
import '../services/services.dart';
import 'artwork.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playerSvc,
      builder: (context, _) {
        final t = playerSvc.current;
        if (t == null) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: Material(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(PageRouteBuilder(
                pageBuilder: (_, __, ___) => const NowPlayingPage(),
                transitionsBuilder: (_, anim, __, child) => SlideTransition(
                  position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                      .chain(CurveTween(curve: Curves.easeOutCubic))
                      .animate(anim),
                  child: child,
                ),
              )),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 4, 6),
                    child: Row(
                      children: [
                        Artwork(url: t.artSmall, size: 44, radius: 8),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text(t.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        StreamBuilder<PlayerState>(
                          stream: playerSvc.player.playerStateStream,
                          builder: (_, snap) {
                            final playing = snap.data?.playing ?? false;
                            return IconButton(
                              icon: Icon(playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded),
                              iconSize: 30,
                              onPressed: playerSvc.toggle,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next_rounded),
                          iconSize: 28,
                          onPressed: playerSvc.next,
                        ),
                      ],
                    ),
                  ),
                  StreamBuilder<Duration>(
                    stream: playerSvc.player.positionStream,
                    builder: (_, snap) {
                      final total = playerSvc.player.duration ??
                          Duration(seconds: t.durationSec);
                      final pos = snap.data ?? Duration.zero;
                      final v = total.inMilliseconds == 0
                          ? 0.0
                          : (pos.inMilliseconds / total.inMilliseconds)
                              .clamp(0.0, 1.0);
                      return LinearProgressIndicator(value: v, minHeight: 2);
                    },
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

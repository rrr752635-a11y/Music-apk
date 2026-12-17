import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/services.dart';
import 'artwork.dart';

class TrackListView extends StatelessWidget {
  final List<Track> tracks;
  const TrackListView({super.key, required this.tracks});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playerSvc,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 4),
          itemCount: tracks.length,
          itemBuilder: (context, i) {
            final t = tracks[i];
            final selected = playerSvc.current?.id == t.id;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Artwork(url: t.artSmall, size: 52),
              title: Text(t.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? scheme.primary : null)),
              subtitle: Text(t.artist,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: selected
                  ? Icon(Icons.graphic_eq_rounded, color: scheme.primary)
                  : (t.durationSec > 0
                      ? Text(fmtDuration(Duration(seconds: t.durationSec)),
                          style: Theme.of(context).textTheme.bodySmall)
                      : null),
              onTap: () => playerSvc.playQueue(tracks, i, saving: net.saving),
            );
          },
        );
      },
    );
  }
}

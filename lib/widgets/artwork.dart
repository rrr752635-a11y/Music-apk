import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

String fmtDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return d.inHours > 0 ? '${d.inHours}:${m.padLeft(2, '0')}:$s' : '$m:$s';
}

/// Cover lagu dengan cache di disk, supaya gambar tidak diunduh ulang.
class Artwork extends StatelessWidget {
  final String? url;
  final double size;
  final double radius;

  const Artwork({super.key, required this.url, this.size = 52, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: size,
      height: size,
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.music_note_rounded,
          size: size * 0.45, color: scheme.onSurfaceVariant),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              memCacheWidth:
                  (size * MediaQuery.of(context).devicePixelRatio).round(),
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) => placeholder,
            ),
    );
  }
}

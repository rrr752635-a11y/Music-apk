import 'package:flutter/material.dart';
import '../services/services.dart';
import '../widgets/track_list_view.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit',
            style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          if (favorites.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border_rounded, size: 48),
                  SizedBox(height: 12),
                  Text('Belum ada favorit'),
                  SizedBox(height: 4),
                  Text('Ketuk hati di layar pemutar untuk menyimpan lagu'),
                ],
              ),
            );
          }
          return TrackListView(tracks: List.of(favorites.items));
        },
      ),
    );
  }
}

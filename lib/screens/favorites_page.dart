import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'anime_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late final Box _favoritesBox;

  @override
  void initState() {
    super.initState();
    _favoritesBox = Hive.box('anime_favorites');
  }

  @override
  Widget build(BuildContext context) {
    final accentRed = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorite Anime',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: _favoritesBox.listenable(),
        builder: (context, Box box, _) {
          if (box.values.isEmpty) {
            return const Center(
              child: Text('Belum ada anime favorit'),
            );
          }

          final keys = box.keys.toList();

          return ListView.builder(
            itemCount: keys.length,
            itemBuilder: (context, index) {
              final key = keys[index];
              final value = box.get(key) as Map;

              final String title = value['title'] as String? ?? '';
              final String imageUrl = value['image_url'] as String? ?? '';
              final double score =
                  (value['score'] as num?)?.toDouble() ?? 0.0;
              final int episodes = value['episodes'] as int? ?? 0;
              final int malId = value['mal_id'] as int? ?? 0;

              return Dismissible(
                key: Key(key.toString()),
                background: Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 24),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  box.delete(key);
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AnimeDetailPage(
                            malId: malId,
                            initialTitle: title,
                          ),
                        ),
                      );
                    },
                    leading: imageUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              imageUrl,
                              width: 60,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.image_not_supported),
                    title: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Score: ${score.toStringAsFixed(1)} | Episodes: $episodes',
                    ),
                    trailing: Icon(
                      Icons.favorite,
                      color: accentRed,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

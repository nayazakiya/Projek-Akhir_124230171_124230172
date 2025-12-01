import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/anime_model.dart';
import '../services/anime_data_source.dart';
import 'anime_detail_page.dart'; 

class AnimeListPage extends StatefulWidget {
  const AnimeListPage({super.key});

  @override
  State<AnimeListPage> createState() => _AnimeListPageState();
}

class _AnimeListPageState extends State<AnimeListPage> {
  late Future<AnimeListResponse> _futureAnime;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _futureAnime = _loadAnime();
  }

  Future<AnimeListResponse> _loadAnime() async {
    final json = await AnimeDataSource.instance.loadTopAnime();
    return AnimeListResponse.fromJson(json);
  }

  Future<void> _refresh() async {
    setState(() {
      _futureAnime = _loadAnime();
    });
    await _futureAnime;
  }

  @override
  Widget build(BuildContext context) {
    final Box favoritesBox = Hive.box('anime_favorites');
    final accentRed = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Top Anime',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari anime...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<AnimeListResponse>(
              future: _futureAnime,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Terjadi error saat memuat data'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allAnime = snapshot.data!.data;
                List<Anime> animeList = allAnime;

                if (_searchQuery.isNotEmpty) {
                  animeList = allAnime
                      .where((anime) =>
                          (anime.title ?? '')
                              .toLowerCase()
                              .contains(_searchQuery))
                      .toList();
                }

                if (animeList.isEmpty) {
                  return const Center(child: Text('Anime tidak ditemukan'));
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: animeList.length,
                    itemBuilder: (context, index) {
                      final anime = animeList[index];
                      final int malId = anime.malId ?? 0;
                      final bool isFav = favoritesBox.containsKey(malId);

                      return Card(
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
                                  initialTitle: anime.title ?? 'Detail Anime',
                                ),
                              ),
                            );
                          },
                          leading: anime.imageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    anime.imageUrl!,
                                    width: 60,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(Icons.image_not_supported),
                          title: Text(
                            anime.title ?? '-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            'Score: ${anime.score?.toStringAsFixed(1) ?? '-'}'
                            '  •  Episodes: ${anime.episodes ?? '-'}',
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              isFav
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color:
                                  isFav ? accentRed : Colors.grey.shade400,
                            ),
                            onPressed: () {
                              setState(() {
                                if (isFav) {
                                  favoritesBox.delete(malId);
                                } else {
                                  favoritesBox.put(malId, {
                                    'mal_id': malId,
                                    'title': anime.title ?? '',
                                    'image_url': anime.imageUrl ?? '',
                                    'score': anime.score ?? 0.0,
                                    'episodes': anime.episodes ?? 0,
                                  });
                                }
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

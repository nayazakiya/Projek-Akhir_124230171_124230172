import 'base_network.dart';

class AnimeDataSource {
  AnimeDataSource._();

  static final AnimeDataSource instance = AnimeDataSource._();

  // Top anime
  Future<Map<String, dynamic>> loadTopAnime() {
    return BaseNetwork.get('top/anime?sfw=true');
  }

  // Detail anime
  Future<Map<String, dynamic>> loadAnimeDetail(int malId) {
    return BaseNetwork.get('anime/$malId');
  }
}

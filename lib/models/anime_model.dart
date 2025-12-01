class AnimeListResponse {
  final List<Anime> data;

  AnimeListResponse({required this.data});

  factory AnimeListResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    final animeList = list.map((e) => Anime.fromJson(e)).toList();
    return AnimeListResponse(data: animeList);
  }
}

class Anime {
  final int? malId;
  final String? title;
  final String? imageUrl;
  final double? score;
  final int? episodes;

  Anime({
    this.malId,
    this.title,
    this.imageUrl,
    this.score,
    this.episodes,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    String? img;
    final images = json['images'];
    if (images != null && images['jpg'] != null) {
      img = images['jpg']['image_url'] as String?;
    }

    return Anime(
      malId: json['mal_id'] as int?,
      title: json['title'] as String?,
      imageUrl: img,
      score: (json['score'] as num?)?.toDouble(),
      episodes: json['episodes'] as int?,
    );
  }
}

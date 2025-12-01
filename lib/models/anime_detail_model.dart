class AnimeDetail {
  final int? malId;
  final String? title;
  final String? imageUrl;
  final double? score;
  final int? episodes;
  final String? status;
  final String? synopsis;
  final List<String> genres;
  final String? trailerUrl;       
  final String? trailerYoutubeId; 

  AnimeDetail({
    this.malId,
    this.title,
    this.imageUrl,
    this.score,
    this.episodes,
    this.status,
    this.synopsis,
    required this.genres,
    this.trailerUrl,
    this.trailerYoutubeId,
  });

  factory AnimeDetail.fromJson(Map<String, dynamic> json) {
   
    final data = json['data'] as Map<String, dynamic>;

    // gambar
    String? img;
    final images = data['images'];
    if (images != null && images['jpg'] != null) {
      img = images['jpg']['image_url'] as String?;
    }

    // genre
    final genresJson = data['genres'] as List<dynamic>? ?? [];
    final genresList = genresJson
        .map((g) => g['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    // trailer
    String? trailerUrl;
    String? youtubeId;
    final trailer = data['trailer'];
    if (trailer != null) {
      trailerUrl = trailer['url'] as String?;
      youtubeId = trailer['youtube_id'] as String?;
    }

    return AnimeDetail(
      malId: data['mal_id'] as int?,
      title: data['title'] as String?,
      imageUrl: img,
      score: (data['score'] as num?)?.toDouble(),
      episodes: data['episodes'] as int?,
      status: data['status'] as String?,
      synopsis: data['synopsis'] as String?,
      genres: genresList,
      trailerUrl: trailerUrl,
      trailerYoutubeId: youtubeId,
    );
  }
}

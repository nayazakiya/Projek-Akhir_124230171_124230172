import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/anime_detail_model.dart';
import '../services/anime_data_source.dart';

class AnimeDetailPage extends StatefulWidget {
  final int malId;
  final String initialTitle; // judul sementara saat loading

  const AnimeDetailPage({
    super.key,
    required this.malId,
    required this.initialTitle,
  });

  @override
  State<AnimeDetailPage> createState() => _AnimeDetailPageState();
}

class _AnimeDetailPageState extends State<AnimeDetailPage> {
  late Future<AnimeDetail> _futureDetail;

  @override
  void initState() {
    super.initState();
    _futureDetail = _loadDetail();
  }

  Future<AnimeDetail> _loadDetail() async {
    final json = await AnimeDataSource.instance.loadAnimeDetail(widget.malId);
    return AnimeDetail.fromJson(json);
  }

  Future<void> _openTrailer(AnimeDetail detail) async {
    String url;

    // 1. Kalau API sudah kasih URL trailer → pakai itu
    if (detail.trailerUrl != null) {
      url = detail.trailerUrl!;
    }
    // 2. Kalau ada youtube_id → buat URL YouTube
    else if (detail.trailerYoutubeId != null) {
      url = 'https://www.youtube.com/watch?v=${detail.trailerYoutubeId}';
    }
    // 3. Kalau dua-duanya null → fallback ke hasil pencarian YouTube
    else {
      final title = detail.title ?? '';
      final query = Uri.encodeComponent('$title trailer');
      url = 'https://www.youtube.com/results?search_query=$query';
    }

    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka trailer')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentRed = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialTitle),
      ),
      body: FutureBuilder<AnimeDetail>(
        future: _futureDetail,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat detail anime'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final detail = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Poster
                if (detail.imageUrl != null)
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        detail.imageUrl!,
                        height: 260,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Judul
                Text(
                  detail.title ?? '-',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Score / episodes / status
                Wrap(
                  spacing: 8,
                  runSpacing: -8,
                  children: [
                    Chip(
                      label: Text(
                        'Score: ${detail.score?.toStringAsFixed(1) ?? '-'}',
                      ),
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                    Chip(
                      label: Text(
                        'Episodes: ${detail.episodes ?? '-'}',
                      ),
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                    Chip(
                      label: Text(detail.status ?? 'Unknown status'),
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Genre
                if (detail.genres.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: detail.genres
                        .map(
                          (g) => Chip(
                            label: Text(g),
                            backgroundColor: accentRed.withOpacity(0.15),
                          ),
                        )
                        .toList(),
                  ),

                const SizedBox(height: 16),

                // Synopsis
                const Text(
                  'Synopsis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  detail.synopsis ?? 'Tidak ada sinopsis.',
                  textAlign: TextAlign.justify,
                ),

                // Tombol WATCH TRAILER 
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openTrailer(detail),
                      icon: const Icon(Icons.play_circle_fill),
                      label: const Text(
                        'Watch Trailer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

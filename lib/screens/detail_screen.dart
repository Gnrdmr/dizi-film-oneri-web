import 'package:flutter/material.dart';
import '../models/movie.dart';

class DetailScreen extends StatelessWidget {
  final Movie item;

  const DetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final hasPoster = item.posterUrl.isNotEmpty;
    final typeLabel = item.mediaType == 'tv' ? 'Dizi' : 'Film';

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasPoster)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    item.posterUrl,
                    height: 320,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 200,
                      child: Center(child: Icon(Icons.movie, size: 64)),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              item.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '$typeLabel • Puan: ${item.voteAverage.toStringAsFixed(1)}${item.releaseDate.isNotEmpty ? ' • ${item.releaseDate}' : ''}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Özet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              item.overview.isNotEmpty
                  ? item.overview
                  : 'Bu içerik için Türkçe özet bilgisi bulunmuyor.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
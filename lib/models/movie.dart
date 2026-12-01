class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final double voteAverage;
  final String releaseDate;
  final String mediaType; // 'movie' veya 'tv'

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    this.releaseDate = '',
    this.mediaType = 'movie',
  });

  String get posterUrl => posterPath.isNotEmpty
      ? 'https://image.tmdb.org/t/p/w500$posterPath'
      : '';

  // home_screen.dart içindeki mevcut kullanımla uyumluluk için
  String get fullPosterUrl => posterUrl;
  String get PosterUrl => posterUrl;

  factory Movie.fromJson(
    Map<String, dynamic> json, {
    String mediaType = 'movie',
  }) {
    return Movie(
      id: json['id'] ?? 0,
      title: (json['title'] ?? json['name'] ?? 'Başlıksız').toString(),
      overview: (json['overview'] ?? '').toString(),
      posterPath: (json['poster_path'] ?? '').toString(),
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate:
          (json['release_date'] ?? json['first_air_date'] ?? '').toString(),
      mediaType: mediaType,
    );
  }
}

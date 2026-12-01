import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../models/tv_show.dart';

class TmdbService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  String get _apiKey => dotenv.env['TMDB_API_KEY'] ?? '';

  Future<List<Movie>> getPopularMovies() {
    return fetchContents('popular_movies');
  }

  // 'popular_movies', 'upcoming_movies', 'popular_tv'
  Future<List<Movie>> fetchContents(String categoryKey) async {
    if (_apiKey.isEmpty) {
      throw Exception('TMDB_API_KEY bulunamadı (.env dosyasını kontrol et).');
    }

    String endpoint;
    String mediaType = 'movie';

    switch (categoryKey) {
      case 'upcoming_movies':
        endpoint = 'movie/upcoming';
        mediaType = 'movie';
        break;
      case 'popular_tv':
        endpoint = 'tv/popular';
        mediaType = 'tv';
        break;
      case 'popular_movies':
      default:
        endpoint = 'movie/popular';
        mediaType = 'movie';
        break;
    }

    final url = Uri.parse(
      '$_baseUrl/$endpoint?api_key=$_apiKey&language=tr-TR&page=1',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List rawList = (data['results'] as List?) ?? [];
      return rawList
          .where((item) => item is Map<String, dynamic>)
          .map((item) =>
              Movie.fromJson(item as Map<String, dynamic>, mediaType: mediaType))
          .toList();
    } else {
      throw Exception('TMDB verisi alınamadı (Kod: ${response.statusCode})');
    }
  }

  Future<List<TvShow>> fetchPopularTvShows() async {
    if (_apiKey.isEmpty) {
      throw Exception('TMDB_API_KEY bulunamadı (.env dosyasını kontrol et).');
    }

    final url = Uri.parse(
      '$_baseUrl/tv/popular?api_key=$_apiKey&language=tr-TR&page=1',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List rawList = (data['results'] as List?) ?? [];
      return rawList
          .where((item) => item is Map<String, dynamic>)
          .map((item) => TvShow.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Diziler alınamadı (Kod: ${response.statusCode})');
    }
  }

  Future<List<Movie>> searchContents(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return [];

    if (_apiKey.isEmpty) {
      throw Exception('TMDB_API_KEY bulunamadı (.env dosyasını kontrol et).');
    }

    final encodedQuery = Uri.encodeQueryComponent(trimmedQuery);
    final url = Uri.parse(
      '$_baseUrl/search/multi?api_key=$_apiKey&language=tr-TR&query=$encodedQuery&page=1',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List rawList = (data['results'] as List?) ?? [];

      return rawList
          .where((item) => item is Map<String, dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .where((item) {
            final type = item['media_type'];
            return type == 'movie' || type == 'tv';
          })
          .map((item) {
            final type = item['media_type']?.toString() ?? 'movie';
            return Movie.fromJson(item, mediaType: type);
          })
          .toList();
    } else {
      throw Exception('Arama yapılamadı (Kod: ${response.statusCode})');
    }
  }
}
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../models/tv_show.dart';

class TmdbService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  String get _apiKey {
    final key = dotenv.env['TMDB_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('TMDB_API_KEY bulunamadı. .env dosyasını kontrol et.');
    }
    return key;
  }

  Uri _buildUri(String path, {Map<String, String>? extraParams}) {
    final params = <String, String>{
      'api_key': _apiKey,
      'language': 'tr-TR',
      ...?extraParams,
    };
    return Uri.parse('$_baseUrl$path').replace(queryParameters: params);
  }

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    final uri = _buildUri('/movie/popular', extraParams: {'page': '$page'});
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Popüler filmler alınamadı (HTTP ${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? []);
    return results
        .map((item) => Movie.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<TvShow>> getPopularTvShows({int page = 1}) async {
    final uri = _buildUri('/tv/popular', extraParams: {'page': '$page'});
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Popüler diziler alınamadı (HTTP ${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? []);
    return results
        .map((item) => TvShow.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];
    final uri = _buildUri(
      '/search/movie',
      extraParams: {'query': query.trim(), 'page': '$page'},
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Film araması başarısız (HTTP ${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? []);
    return results
        .map((item) => Movie.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
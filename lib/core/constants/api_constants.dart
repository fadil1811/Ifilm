// lib/core/constants/api_constants.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static String get apiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static String get baseUrl => dotenv.env['TMDB_BASE_URL'] ?? 'https://api.themoviedb.org/3';
  static String get imageBaseUrl => dotenv.env['TMDB_IMAGE_BASE_URL'] ?? 'https://image.tmdb.org/t/p';

  // Image sizes
  static const String posterSize = '/w342';
  static const String backdropSize = '/w780';
  static const String profileSize = '/w185';
  static const String originalSize = '/original';

  // Endpoints
  static const String popularMovies = '/movie/popular';
  static const String topRatedMovies = '/movie/top_rated';
  static const String upcomingMovies = '/movie/upcoming';
  static const String nowPlayingMovies = '/movie/now_playing';
  static const String movieDetail = '/movie/';
  static const String searchMovie = '/search/movie';
  static const String movieVideos = '/videos';
  static const String movieCredits = '/credits';
  static const String movieRecommendations = '/recommendations';
  static const String movieSimilar = '/similar';
  static const String movieReviews = '/reviews';
  static const String genres = '/genre/movie/list';

  // Poster URL builder
  static String posterUrl(String? path, {String size = '/w342'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl$size$path';
  }

  static String backdropUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl$backdropSize$path';
  }

  static String profileUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl$profileSize$path';
  }
}
// lib/features/movies/data/datasources/movie_remote_datasource.dart
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/movie_model.dart';

abstract class MovieRemoteDataSource {
  Future<MovieListResultModel> getAllMovies({int page = 1, int? year});
  Future<MovieListResultModel> getPopularMovies({int page = 1, int? year});
  Future<MovieListResultModel> getTopRatedMovies({int page = 1, int? year});
  Future<MovieListResultModel> getUpcomingMovies({int page = 1, int? year});
  Future<MovieListResultModel> getNowPlayingMovies({int page = 1, int? year});
  Future<MovieDetailModel> getMovieDetail(int movieId);
  Future<List<GenreModel>> getGenres();
  Future<MovieListResultModel> getMoviesByGenre({required List<int> genreIds, int page = 1});
  Future<MovieListResultModel> searchMovies({required String query, int page = 1});
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  final Dio dio;

  MovieRemoteDataSourceImpl(this.dio);

  @override
  Future<MovieListResultModel> getAllMovies({int page = 1, int? year}) async {
    try {
      final response = await dio.get(
        '/discover/movie',
        queryParameters: year != null
            ? {'page': page, 'primary_release_year': year, 'sort_by': 'popularity.desc'}
            : {'page': page, 'sort_by': 'popularity.desc'},
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieListResultModel> getPopularMovies({int page = 1, int? year}) async {
    try {
      final response = await dio.get(
        year != null ? '/discover/movie' : ApiConstants.popularMovies,
        queryParameters: year != null
            ? {'page': page, 'primary_release_year': year, 'sort_by': 'popularity.desc'}
            : {'page': page},
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieListResultModel> getTopRatedMovies({int page = 1, int? year}) async {
    try {
      final response = await dio.get(
        year != null ? '/discover/movie' : ApiConstants.topRatedMovies,
        queryParameters: year != null
            ? {'page': page, 'primary_release_year': year, 'sort_by': 'vote_average.desc', 'vote_count.gte': 200}
            : {'page': page},
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieListResultModel> getUpcomingMovies({int page = 1, int? year}) async {
    try {
      final response = await dio.get(
        year != null ? '/discover/movie' : ApiConstants.upcomingMovies,
        queryParameters: year != null
            ? {'page': page, 'primary_release_year': year, 'sort_by': 'popularity.desc'}
            : {'page': page},
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieListResultModel> getNowPlayingMovies({int page = 1, int? year}) async {
    try {
      final response = await dio.get(
        year != null ? '/discover/movie' : ApiConstants.nowPlayingMovies,
        queryParameters: year != null
            ? {'page': page, 'primary_release_year': year, 'with_release_type': '2|3', 'sort_by': 'popularity.desc'}
            : {'page': page},
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieDetailModel> getMovieDetail(int movieId) async {
    try {
      final response = await dio.get(
        '${ApiConstants.movieDetail}$movieId',
        queryParameters: {
          'append_to_response': 'credits,videos,recommendations,reviews',
          'include_video_language': 'id,en,null',
        },
      );
      
      var model = MovieDetailModel.fromJson(response.data as Map<String, dynamic>);
      
      // Fallback for overview if empty
      if (model.overview == null || model.overview!.trim().isEmpty) {
        try {
          final enResponse = await dio.get(
            '${ApiConstants.movieDetail}$movieId',
            queryParameters: {
              'language': 'en-US',
            },
          );
          final enOverview = enResponse.data['overview'] as String?;
          if (enOverview != null && enOverview.isNotEmpty) {
            final json = response.data as Map<String, dynamic>;
            json['overview'] = enOverview;
            model = MovieDetailModel.fromJson(json);
          }
        } catch (_) {
          // Ignore error on fallback
        }
      }
      
      return model;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<GenreModel>> getGenres() async {
    try {
      final response = await dio.get(ApiConstants.genres);
      final genres = (response.data['genres'] as List<dynamic>?)
              ?.map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return genres;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieListResultModel> getMoviesByGenre({
    required List<int> genreIds,
    int page = 1,
  }) async {
    try {
      final response = await dio.get(
        '/discover/movie',
        queryParameters: {
          'with_genres': genreIds.join(','),
          'page': page,
          'sort_by': 'popularity.desc',
        },
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<MovieListResultModel> searchMovies({
    required String query,
    int page = 1,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.searchMovie,
        queryParameters: {'query': query, 'page': page},
      );
      return MovieListResultModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException();
      case DioExceptionType.connectionError:
        return NetworkException();
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final msg = e.response?.data?['status_message'] ?? 'Kesalahan server';
        if (code == 404) return NotFoundException(msg);
        return ServerException(message: msg, statusCode: code);
      default:
        return ServerException(message: e.message ?? 'Terjadi kesalahan');
    }
  }
}
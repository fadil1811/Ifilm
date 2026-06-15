// lib/features/favorite/data/datasources/favorite_local_datasource.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../movies/data/models/movie_model.dart';
import '../../../movies/domain/entities/movie_entity.dart';
import '../../../../core/errors/exceptions.dart';

abstract class FavoriteLocalDataSource {
  Future<List<MovieEntity>> getFavorites();
  Future<void> addFavorite(MovieEntity movie);
  Future<void> removeFavorite(int movieId);
  Future<bool> isFavorite(int movieId);
}

class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _favoritesKey = 'ifilm_favorites';

  FavoriteLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<List<MovieEntity>> getFavorites() async {
    try {
      final jsonString = sharedPreferences.getString(_favoritesKey);
      if (jsonString == null) return [];
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheException('Gagal memuat data favorit.');
    }
  }

  @override
  Future<void> addFavorite(MovieEntity movie) async {
    try {
      final current = await getFavorites();
      if (current.any((m) => m.id == movie.id)) return;
      current.add(movie);
      final jsonList = current.map((m) {
        if (m is MovieModel) return m.toJson();
        return MovieModel(
          id: m.id, title: m.title, overview: m.overview,
          posterPath: m.posterPath, backdropPath: m.backdropPath,
          voteAverage: m.voteAverage, voteCount: m.voteCount,
          releaseDate: m.releaseDate, genreIds: m.genreIds,
          originalLanguage: m.originalLanguage, adult: m.adult,
          popularity: m.popularity,
        ).toJson();
      }).toList();
      await sharedPreferences.setString(_favoritesKey, json.encode(jsonList));
    } catch (e) {
      throw CacheException('Gagal menyimpan favorit.');
    }
  }

  @override
  Future<void> removeFavorite(int movieId) async {
    try {
      final current = await getFavorites();
      current.removeWhere((m) => m.id == movieId);
      final jsonList = current.map((m) {
        if (m is MovieModel) return m.toJson();
        return MovieModel(
          id: m.id, title: m.title, overview: m.overview,
          posterPath: m.posterPath, backdropPath: m.backdropPath,
          voteAverage: m.voteAverage, voteCount: m.voteCount,
          releaseDate: m.releaseDate, genreIds: m.genreIds,
          originalLanguage: m.originalLanguage, adult: m.adult,
          popularity: m.popularity,
        ).toJson();
      }).toList();
      await sharedPreferences.setString(_favoritesKey, json.encode(jsonList));
    } catch (e) {
      throw CacheException('Gagal menghapus favorit.');
    }
  }

  @override
  Future<bool> isFavorite(int movieId) async {
    try {
      final current = await getFavorites();
      return current.any((m) => m.id == movieId);
    } catch (_) {
      return false;
    }
  }
}
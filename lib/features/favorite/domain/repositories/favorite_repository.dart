// lib/features/favorite/domain/repositories/favorite_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../movies/domain/entities/movie_entity.dart';

abstract class FavoriteRepository {
  Future<Either<Failure, List<MovieEntity>>> getFavorites();
  Future<Either<Failure, void>> addFavorite(MovieEntity movie);
  Future<Either<Failure, void>> removeFavorite(int movieId);
  Future<Either<Failure, bool>> isFavorite(int movieId);
}
// lib/features/movies/domain/entities/movie_entity.dart
import 'package:equatable/equatable.dart';

class MovieEntity extends Equatable {
  final int id;
  final String title;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final String? releaseDate;
  final List<int> genreIds;
  final String? originalLanguage;
  final bool adult;
  final double popularity;

  const MovieEntity({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    this.releaseDate,
    required this.genreIds,
    this.originalLanguage,
    required this.adult,
    required this.popularity,
  });

  @override
  List<Object?> get props => [
        id, title, overview, posterPath, backdropPath,
        voteAverage, voteCount, releaseDate, genreIds,
        originalLanguage, adult, popularity,
      ];
}

class MovieDetailEntity extends Equatable {
  final int id;
  final String title;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int voteCount;
  final String? releaseDate;
  final List<GenreEntity> genres;
  final String? originalLanguage;
  final int? runtime;
  final String? tagline;
  final String? status;
  final double? budget;
  final double? revenue;
  final String? homepage;
  final List<CastEntity> cast;
  final List<CrewEntity> crew;
  final List<VideoEntity> videos;
  final List<MovieEntity> recommendations;
  final List<ReviewEntity> reviews;

  const MovieDetailEntity({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.voteCount,
    this.releaseDate,
    required this.genres,
    this.originalLanguage,
    this.runtime,
    this.tagline,
    this.status,
    this.budget,
    this.revenue,
    this.homepage,
    required this.cast,
    required this.crew,
    required this.videos,
    required this.recommendations,
    required this.reviews,
  });

  @override
  List<Object?> get props => [id, title];
}

class GenreEntity extends Equatable {
  final int id;
  final String name;

  const GenreEntity({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

class CastEntity extends Equatable {
  final int id;
  final String name;
  final String? character;
  final String? profilePath;
  final int order;

  const CastEntity({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
    required this.order,
  });

  @override
  List<Object?> get props => [id, name];
}

class CrewEntity extends Equatable {
  final int id;
  final String name;
  final String? job;
  final String? department;
  final String? profilePath;

  const CrewEntity({
    required this.id,
    required this.name,
    this.job,
    this.department,
    this.profilePath,
  });

  @override
  List<Object?> get props => [id, name];
}

class VideoEntity extends Equatable {
  final String id;
  final String key;
  final String name;
  final String type;
  final String site;

  const VideoEntity({
    required this.id,
    required this.key,
    required this.name,
    required this.type,
    required this.site,
  });

  bool get isYouTubeTrailer => site == 'YouTube' && type == 'Trailer';

  @override
  List<Object?> get props => [id, key];
}

class ReviewEntity extends Equatable {
  final String id;
  final String author;
  final String? authorUsername;
  final String? avatarPath;
  final double? rating;
  final String content;
  final String? createdAt;

  const ReviewEntity({
    required this.id,
    required this.author,
    this.authorUsername,
    this.avatarPath,
    this.rating,
    required this.content,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, author];
}

class MovieListResult extends Equatable {
  final List<MovieEntity> movies;
  final int page;
  final int totalPages;
  final int totalResults;

  const MovieListResult({
    required this.movies,
    required this.page,
    required this.totalPages,
    required this.totalResults,
  });

  @override
  List<Object?> get props => [movies, page, totalPages];
}
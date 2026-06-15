// lib/features/movies/data/models/movie_model.dart
import '../../domain/entities/movie_entity.dart';

class MovieModel extends MovieEntity {
  const MovieModel({
    required super.id,
    required super.title,
    super.overview,
    super.posterPath,
    super.backdropPath,
    required super.voteAverage,
    required super.voteCount,
    super.releaseDate,
    required super.genreIds,
    super.originalLanguage,
    required super.adult,
    required super.popularity,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: json['vote_count'] as int? ?? 0,
      releaseDate: json['release_date'] as String?,
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      originalLanguage: json['original_language'] as String?,
      adult: json['adult'] as bool? ?? false,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'vote_average': voteAverage,
        'vote_count': voteCount,
        'release_date': releaseDate,
        'genre_ids': genreIds,
        'original_language': originalLanguage,
        'adult': adult,
        'popularity': popularity,
      };
}

class MovieListResultModel {
  final List<MovieModel> movies;
  final int page;
  final int totalPages;
  final int totalResults;

  const MovieListResultModel({
    required this.movies,
    required this.page,
    required this.totalPages,
    required this.totalResults,
  });

  factory MovieListResultModel.fromJson(Map<String, dynamic> json) {
    return MovieListResultModel(
      movies: (json['results'] as List<dynamic>?)
              ?.map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      page: json['page'] as int? ?? 1,
      totalPages: json['total_pages'] as int? ?? 1,
      totalResults: json['total_results'] as int? ?? 0,
    );
  }

  MovieListResult toEntity() => MovieListResult(
        movies: movies,
        page: page,
        totalPages: totalPages,
        totalResults: totalResults,
      );
}

class GenreModel extends GenreEntity {
  const GenreModel({required super.id, required super.name});

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
    );
  }
}

class CastModel extends CastEntity {
  const CastModel({
    required super.id,
    required super.name,
    super.character,
    super.profilePath,
    required super.order,
  });

  factory CastModel.fromJson(Map<String, dynamic> json) {
    return CastModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      character: json['character'] as String?,
      profilePath: json['profile_path'] as String?,
      order: json['order'] as int? ?? 0,
    );
  }
}

class CrewModel extends CrewEntity {
  const CrewModel({
    required super.id,
    required super.name,
    super.job,
    super.department,
    super.profilePath,
  });

  factory CrewModel.fromJson(Map<String, dynamic> json) {
    return CrewModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      job: json['job'] as String?,
      department: json['department'] as String?,
      profilePath: json['profile_path'] as String?,
    );
  }
}

class VideoModel extends VideoEntity {
  const VideoModel({
    required super.id,
    required super.key,
    required super.name,
    required super.type,
    required super.site,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] as String? ?? '',
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      site: json['site'] as String? ?? '',
    );
  }
}

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.author,
    super.authorUsername,
    super.avatarPath,
    super.rating,
    required super.content,
    super.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final authorDetails = json['author_details'] as Map<String, dynamic>?;
    return ReviewModel(
      id: json['id'] as String? ?? '',
      author: json['author'] as String? ?? '',
      authorUsername: authorDetails?['username'] as String?,
      avatarPath: authorDetails?['avatar_path'] as String?,
      rating: (authorDetails?['rating'] as num?)?.toDouble(),
      content: json['content'] as String? ?? '',
      createdAt: json['created_at'] as String?,
    );
  }
}

class MovieDetailModel extends MovieDetailEntity {
  const MovieDetailModel({
    required super.id,
    required super.title,
    super.overview,
    super.posterPath,
    super.backdropPath,
    required super.voteAverage,
    required super.voteCount,
    super.releaseDate,
    required super.genres,
    super.originalLanguage,
    super.runtime,
    super.tagline,
    super.status,
    super.budget,
    super.revenue,
    super.homepage,
    required super.cast,
    required super.crew,
    required super.videos,
    required super.recommendations,
    required super.reviews,
  });

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final credits = json['credits'] as Map<String, dynamic>?;
    final castList = (credits?['cast'] as List<dynamic>?)
            ?.map((e) => CastModel.fromJson(e as Map<String, dynamic>))
            .take(20)
            .toList() ??
        [];
    final crewList = (credits?['crew'] as List<dynamic>?)
            ?.map((e) => CrewModel.fromJson(e as Map<String, dynamic>))
            .where((c) => ['Director', 'Producer', 'Screenplay'].contains(c.job))
            .toList() ??
        [];
    final videoResults = (json['videos']?['results'] as List<dynamic>?)
            ?.map((e) => VideoModel.fromJson(e as Map<String, dynamic>))
            .where((v) => v.isYouTubeTrailer)
            .toList() ??
        [];
    final recommendationResults = (json['recommendations']?['results'] as List<dynamic>?)
            ?.map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final reviewResults = (json['reviews']?['results'] as List<dynamic>?)
            ?.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return MovieDetailModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount: json['vote_count'] as int? ?? 0,
      releaseDate: json['release_date'] as String?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      originalLanguage: json['original_language'] as String?,
      runtime: json['runtime'] as int?,
      tagline: json['tagline'] as String?,
      status: json['status'] as String?,
      budget: (json['budget'] as num?)?.toDouble(),
      revenue: (json['revenue'] as num?)?.toDouble(),
      homepage: json['homepage'] as String?,
      cast: castList,
      crew: crewList,
      videos: videoResults,
      recommendations: recommendationResults,
      reviews: reviewResults,
    );
  }
}
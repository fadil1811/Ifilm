// lib/features/movies/presentation/bloc/movie_detail_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/usecases/movie_usecases.dart';
import '../../../../core/utils/usecase.dart';

// ===== EVENTS =====
abstract class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();
  @override
  List<Object?> get props => [];
}

class LoadMovieDetail extends MovieDetailEvent {
  final int movieId;
  const LoadMovieDetail(this.movieId);
  @override
  List<Object?> get props => [movieId];
}

// ===== STATES =====
abstract class MovieDetailState extends Equatable {
  const MovieDetailState();
  @override
  List<Object?> get props => [];
}

class MovieDetailInitial extends MovieDetailState {}
class MovieDetailLoading extends MovieDetailState {}

class MovieDetailLoaded extends MovieDetailState {
  final MovieDetailEntity movie;
  final bool isFavorite;

  const MovieDetailLoaded({required this.movie, this.isFavorite = false});

  MovieDetailLoaded copyWith({MovieDetailEntity? movie, bool? isFavorite}) =>
      MovieDetailLoaded(
        movie: movie ?? this.movie,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  @override
  List<Object?> get props => [movie, isFavorite];
}

class MovieDetailError extends MovieDetailState {
  final String message;
  const MovieDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

// ===== BLOC =====
class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  final GetMovieDetail getMovieDetail;

  MovieDetailBloc(this.getMovieDetail) : super(MovieDetailInitial()) {
    on<LoadMovieDetail>(_onLoadMovieDetail);
  }

  Future<void> _onLoadMovieDetail(
    LoadMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(MovieDetailLoading());
    final result = await getMovieDetail(MovieIdParams(event.movieId));
    result.fold(
      (failure) => emit(MovieDetailError(failure.message)),
      (movie) => emit(MovieDetailLoaded(movie: movie)),
    );
  }
}
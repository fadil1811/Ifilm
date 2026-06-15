// lib/features/favorite/presentation/bloc/favorite_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../movies/domain/entities/movie_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../../../../core/errors/failures.dart';

// ===== EVENTS =====
abstract class FavoriteEvent extends Equatable {
  const FavoriteEvent();
  @override
  List<Object?> get props => [];
}

class LoadFavoritesEvent extends FavoriteEvent {}

class AddToFavoritesEvent extends FavoriteEvent {
  final MovieEntity movie;
  const AddToFavoritesEvent(this.movie);
  @override
  List<Object?> get props => [movie];
}

class RemoveFromFavoritesEvent extends FavoriteEvent {
  final int movieId;
  const RemoveFromFavoritesEvent(this.movieId);
  @override
  List<Object?> get props => [movieId];
}

class CheckFavoriteEvent extends FavoriteEvent {
  final int movieId;
  const CheckFavoriteEvent(this.movieId);
  @override
  List<Object?> get props => [movieId];
}

// ===== STATES =====
abstract class FavoriteState extends Equatable {
  const FavoriteState();
  @override
  List<Object?> get props => [];
}

class FavoriteInitial extends FavoriteState {}
class FavoriteLoading extends FavoriteState {}

class FavoriteLoaded extends FavoriteState {
  final List<MovieEntity> favorites;
  const FavoriteLoaded(this.favorites);
  @override
  List<Object?> get props => [favorites];
}

class FavoriteError extends FavoriteState {
  final String message;
  const FavoriteError(this.message);
  @override
  List<Object?> get props => [message];
}

class FavoriteStatusChecked extends FavoriteState {
  final bool isFavorite;
  final int movieId;
  const FavoriteStatusChecked({required this.isFavorite, required this.movieId});
  @override
  List<Object?> get props => [isFavorite, movieId];
}

// ===== BLOC =====
class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteRepository repository;

  FavoriteBloc(this.repository) : super(FavoriteInitial()) {
    on<LoadFavoritesEvent>(_onLoad);
    on<AddToFavoritesEvent>(_onAdd);
    on<RemoveFromFavoritesEvent>(_onRemove);
    on<CheckFavoriteEvent>(_onCheck);
  }

  Future<void> _onLoad(LoadFavoritesEvent event, Emitter<FavoriteState> emit) async {
    emit(FavoriteLoading());
    final result = await repository.getFavorites();
    result.fold(
      (failure) => emit(FavoriteError(failure.message)),
      (favorites) => emit(FavoriteLoaded(favorites)),
    );
  }

  Future<void> _onAdd(AddToFavoritesEvent event, Emitter<FavoriteState> emit) async {
    await repository.addFavorite(event.movie);
    final result = await repository.getFavorites();
    result.fold(
      (failure) => emit(FavoriteError(failure.message)),
      (favorites) => emit(FavoriteLoaded(favorites)),
    );
  }

  Future<void> _onRemove(RemoveFromFavoritesEvent event, Emitter<FavoriteState> emit) async {
    await repository.removeFavorite(event.movieId);
    final result = await repository.getFavorites();
    result.fold(
      (failure) => emit(FavoriteError(failure.message)),
      (favorites) => emit(FavoriteLoaded(favorites)),
    );
  }

  Future<void> _onCheck(CheckFavoriteEvent event, Emitter<FavoriteState> emit) async {
    final result = await repository.isFavorite(event.movieId);
    result.fold(
      (_) => emit(const FavoriteStatusChecked(isFavorite: false, movieId: 0)),
      (isFav) => emit(FavoriteStatusChecked(isFavorite: isFav, movieId: event.movieId)),
    );
  }
}
// test/features/favorite/presentation/favorite_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ifilm/core/errors/failures.dart';
import 'package:ifilm/features/favorite/domain/repositories/favorite_repository.dart';
import 'package:ifilm/features/favorite/presentation/bloc/favorite_bloc.dart';
import 'package:ifilm/features/movies/domain/entities/movie_entity.dart';

class MockFavoriteRepository extends Mock implements FavoriteRepository {}

void main() {
  late FavoriteBloc bloc;
  late MockFavoriteRepository mockRepo;

  final tMovie = const MovieEntity(
    id: 1,
    title: 'Film Favorit',
    voteAverage: 9.0,
    voteCount: 2000,
    genreIds: [28, 35],
    adult: false,
    popularity: 120.0,
  );

  setUp(() {
    mockRepo = MockFavoriteRepository();
    bloc = FavoriteBloc(mockRepo);
  });

  tearDown(() => bloc.close());

  group('LoadFavoritesEvent', () {
    blocTest<FavoriteBloc, FavoriteState>(
      'harus emit [Loading, Loaded] saat favorit berhasil dimuat',
      build: () {
        when(() => mockRepo.getFavorites())
            .thenAnswer((_) async => Right([tMovie]));
        return bloc;
      },
      act: (b) => b.add(LoadFavoritesEvent()),
      expect: () => [
        FavoriteLoading(),
        FavoriteLoaded([tMovie]),
      ],
    );

    blocTest<FavoriteBloc, FavoriteState>(
      'harus emit [Loading, Error] saat gagal memuat',
      build: () {
        when(() => mockRepo.getFavorites())
            .thenAnswer((_) async => const Left(CacheFailure('Gagal memuat')));
        return bloc;
      },
      act: (b) => b.add(LoadFavoritesEvent()),
      expect: () => [
        FavoriteLoading(),
        const FavoriteError('Gagal memuat'),
      ],
    );
  });

  group('AddToFavoritesEvent', () {
    blocTest<FavoriteBloc, FavoriteState>(
      'harus emit [Loaded] setelah berhasil menambah favorit',
      build: () {
        when(() => mockRepo.addFavorite(tMovie))
            .thenAnswer((_) async => const Right(null));
        when(() => mockRepo.getFavorites())
            .thenAnswer((_) async => Right([tMovie]));
        return bloc;
      },
      act: (b) => b.add(AddToFavoritesEvent(tMovie)),
      expect: () => [FavoriteLoaded([tMovie])],
    );
  });

  group('RemoveFromFavoritesEvent', () {
    blocTest<FavoriteBloc, FavoriteState>(
      'harus emit [Loaded] dengan list kosong setelah menghapus',
      build: () {
        when(() => mockRepo.removeFavorite(tMovie.id))
            .thenAnswer((_) async => const Right(null));
        when(() => mockRepo.getFavorites())
            .thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (b) => b.add(RemoveFromFavoritesEvent(tMovie.id)),
      expect: () => [const FavoriteLoaded([])],
    );
  });
}
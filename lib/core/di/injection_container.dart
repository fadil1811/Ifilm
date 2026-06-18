// lib/core/di/injection_container.dart
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Core
import '../network/dio_client.dart';
import '../network/network_info.dart';

// Features - Movies
import '../../features/movies/data/datasources/movie_remote_datasource.dart';
import '../../features/movies/data/repositories/movie_repository_impl.dart';
import '../../features/movies/domain/repositories/movie_repository.dart';
import '../../features/movies/domain/usecases/movie_usecases.dart';
import '../../features/movies/presentation/bloc/movies_bloc.dart';
import '../../features/movies/presentation/bloc/movie_detail_bloc.dart';
import '../../features/movies/presentation/bloc/explore_bloc.dart';

// Features - Search
import '../../features/search/presentation/bloc/search_bloc.dart';

// Features - Favorite
import '../../features/favorite/data/datasources/favorite_local_datasource.dart';
import '../../features/favorite/data/repositories/favorite_repository_impl.dart';
import '../../features/favorite/domain/repositories/favorite_repository.dart';
import '../../features/favorite/presentation/bloc/favorite_bloc.dart';

// Shared
import '../../shared/theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ==================== EXTERNAL ====================
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<Dio>(() => DioClient.instance);
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  // ==================== CORE ====================
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  // ==================== MOVIES ====================
  // Data Sources
  sl.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetAllMovies(sl()));
  sl.registerLazySingleton(() => GetPopularMovies(sl()));
  sl.registerLazySingleton(() => GetTopRatedMovies(sl()));
  sl.registerLazySingleton(() => GetUpcomingMovies(sl()));
  sl.registerLazySingleton(() => GetNowPlayingMovies(sl()));
  sl.registerLazySingleton(() => GetMovieDetail(sl()));
  sl.registerLazySingleton(() => GetGenres(sl()));
  sl.registerLazySingleton(() => SearchMovies(sl()));
  sl.registerLazySingleton(() => GetMoviesByGenre(sl()));

  // BLoC
  sl.registerFactory(() => AllMoviesBloc(sl()));
  sl.registerFactory(() => PopularMoviesBloc(sl()));
  sl.registerFactory(() => TopRatedMoviesBloc(sl()));
  sl.registerFactory(() => UpcomingMoviesBloc(sl()));
  sl.registerFactory(() => NowPlayingMoviesBloc(sl()));
  sl.registerFactory(() => MovieDetailBloc(sl()));
  sl.registerFactory(() => SearchBloc(sl()));
  sl.registerFactory(
    () => ExploreBloc(getGenres: sl(), getMoviesByGenre: sl()),
  );

  // ==================== FAVORITES ====================
  // Data Sources
  sl.registerLazySingleton<FavoriteLocalDataSource>(
    () => FavoriteLocalDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(sl()),
  );

  // BLoC
  sl.registerFactory(() => FavoriteBloc(sl()));

  // ==================== SHARED ====================
  sl.registerLazySingleton(() => ThemeCubit());
}
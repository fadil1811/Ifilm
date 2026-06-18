// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/di/injection_container.dart' as di;
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'features/favorite/presentation/bloc/favorite_bloc.dart';
import 'features/movies/presentation/bloc/explore_bloc.dart';
import 'features/movies/presentation/bloc/movie_detail_bloc.dart';
import 'features/movies/presentation/bloc/movies_bloc.dart';
import 'features/search/presentation/bloc/search_bloc.dart';
import 'shared/theme/app_theme.dart';
import 'shared/theme/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load env variables
  await dotenv.load(fileName: '.env');

  // Init dependency injection
  await di.initDependencies();

  // Load saved theme
  await sl<ThemeCubit>().loadTheme();

  // Status bar transparent
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const IFilmApp());
}

class IFilmApp extends StatelessWidget {
  const IFilmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) => sl<ThemeCubit>(),
        ),
        BlocProvider<AllMoviesBloc>(
          create: (_) => sl<AllMoviesBloc>(),
        ),
        BlocProvider<PopularMoviesBloc>(
          create: (_) => sl<PopularMoviesBloc>(),
        ),
        BlocProvider<TopRatedMoviesBloc>(
          create: (_) => sl<TopRatedMoviesBloc>(),
        ),
        BlocProvider<UpcomingMoviesBloc>(
          create: (_) => sl<UpcomingMoviesBloc>(),
        ),
        BlocProvider<NowPlayingMoviesBloc>(
          create: (_) => sl<NowPlayingMoviesBloc>(),
        ),
        BlocProvider<MovieDetailBloc>(
          create: (_) => sl<MovieDetailBloc>(),
        ),
        BlocProvider<SearchBloc>(
          create: (_) => sl<SearchBloc>(),
        ),
        BlocProvider<ExploreBloc>(
          create: (_) => sl<ExploreBloc>(),
        ),
        BlocProvider<FavoriteBloc>(
          create: (_) => sl<FavoriteBloc>(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'IFilm',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
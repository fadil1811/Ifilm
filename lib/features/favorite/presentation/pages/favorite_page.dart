// lib/features/favorite/presentation/pages/favorite_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/movie_card.dart';
import '../bloc/favorite_bloc.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  @override
  void initState() {
    super.initState();
    context.read<FavoriteBloc>().add(LoadFavoritesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.filmFavorit),
      ),
      body: BlocBuilder<FavoriteBloc, FavoriteState>(
        builder: (context, state) {
          if (state is FavoriteLoading) {
            return const MovieGridShimmer();
          }
          if (state is FavoriteLoaded) {
            if (state.favorites.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.favorite_border_rounded,
                title: AppStrings.belumAdaFavorit,
                description: AppStrings.belumAdaFavoritDesc,
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.55,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: state.favorites.length,
              itemBuilder: (context, index) {
                final movie = state.favorites[index];
                return Dismissible(
                  key: Key('fav_${movie.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_rounded, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    context.read<FavoriteBloc>().add(RemoveFromFavoritesEvent(movie.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${movie.title} dihapus dari favorit'),
                        behavior: SnackBarBehavior.floating,
                        action: SnackBarAction(
                          label: 'Urungkan',
                          onPressed: () {
                            context.read<FavoriteBloc>().add(AddToFavoritesEvent(movie));
                          },
                        ),
                      ),
                    );
                  },
                  child: MovieCard(
                    movie: movie,
                    onTap: () => context.push('/movie/${movie.id}', extra: movie),
                  ),
                );
              },
            );
          }
          if (state is FavoriteError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<FavoriteBloc>().add(LoadFavoritesEvent()),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
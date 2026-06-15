// lib/features/search/presentation/pages/search_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/movie_card.dart';
import '../bloc/search_bloc.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<String> _searchHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _searchHistory = prefs.getStringList('ifilm_search_history') ?? [];
    });
  }

  Future<void> _saveToHistory(String query) async {
    if (query.isEmpty) return;
    _searchHistory.remove(query);
    _searchHistory.insert(0, query);
    if (_searchHistory.length > 10) {
      _searchHistory = _searchHistory.take(10).toList();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('ifilm_search_history', _searchHistory);
    if (mounted) setState(() {});
  }

  Future<void> _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('ifilm_search_history');
    if (mounted) setState(() => _searchHistory = []);
  }

  Future<void> _removeFromHistory(String item) async {
    _searchHistory.remove(item);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('ifilm_search_history', _searchHistory);
    if (mounted) setState(() {});
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.trim().isNotEmpty) {
        context.read<SearchBloc>().add(SearchMoviesEvent(query.trim()));
        _saveToHistory(query.trim());
      } else {
        context.read<SearchBloc>().add(ClearSearch());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: false,
          onChanged: _onSearchChanged,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: AppStrings.cariFilm,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      context.read<SearchBloc>().add(ClearSearch());
                      setState(() {});
                    },
                  )
                : null,
            border: InputBorder.none,
            filled: false,
          ),
          onSubmitted: (val) {
            _debounce?.cancel();
            if (val.trim().isNotEmpty) {
              context.read<SearchBloc>().add(SearchMoviesEvent(val.trim()));
              _saveToHistory(val.trim());
            }
          },
        ),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          if (state is SearchInitial) {
            return _buildHistoryView();
          }
          if (state is SearchLoading) {
            return const MovieGridShimmer();
          }
          if (state is SearchLoaded) {
            if (state.movies.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.search_off_rounded,
                title: AppStrings.tidakAdaHasil,
                description: AppStrings.tidakAdaHasilDesc,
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
              itemCount: state.movies.length,
              itemBuilder: (context, index) {
                final movie = state.movies[index];
                return MovieCard(
                  movie: movie,
                  onTap: () => context.push('/movie/${movie.id}', extra: movie),
                );
              },
            );
          }
          if (state is SearchError) {
            return AppErrorWidget(message: state.message);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildHistoryView() {
    if (_searchHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_rounded,
              size: 80,
              color: AppColors.textSecondaryDark.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.cariDenganKataKunci,
              style: TextStyle(color: AppColors.textSecondaryDark),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.riwayatPencarian,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              TextButton(
                onPressed: _clearHistory,
                child: const Text(
                  AppStrings.hapusSemua,
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: _searchHistory.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              color: AppColors.darkDivider,
              indent: 16,
            ),
            itemBuilder: (context, index) {
              final item = _searchHistory[index];
              return ListTile(
                leading: const Icon(
                  Icons.history_rounded,
                  color: AppColors.textSecondaryDark,
                ),
                title: Text(item),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => _removeFromHistory(item),
                ),
                onTap: () {
                  _controller.text = item;
                  setState(() {});
                  _debounce?.cancel();
                  context.read<SearchBloc>().add(SearchMoviesEvent(item));
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
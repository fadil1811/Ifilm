// lib/features/movies/presentation/pages/settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/theme/theme_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          const _SectionHeader(title: 'Tampilan'),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              final isDark = themeMode == ThemeMode.dark;
              return SwitchListTile(
                title: Text(
                  isDark ? AppStrings.modeMalam : AppStrings.modeSiang,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                subtitle: Text(
                  isDark ? 'Tema gelap aktif' : 'Tema terang aktif',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                secondary: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    key: ValueKey(isDark),
                    color: isDark ? AppColors.gold : AppColors.warning,
                  ),
                ),
                value: isDark,
                activeColor: AppColors.primary,
                onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
              );
            },
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          const _SectionHeader(title: 'Tentang Aplikasi'),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('Versi Aplikasi'),
            trailing: Text(
              '1.0.0',
              style: TextStyle(color: AppColors.textSecondaryDark),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.movie_outlined),
            title: const Text('Sumber Data'),
            subtitle: const Text('The Movie Database (TMDB)'),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          const _SectionHeader(title: 'Privasi & Data'),
          ListTile(
            leading: const Icon(Icons.history_rounded),
            title: const Text('Hapus Riwayat Pencarian'),
            onTap: () => _showClearHistoryDialog(context),
          ),
          const SizedBox(height: 40),
          Center(
            child: Text(
              '© 2024 IFilm — Powered by TMDB',
              style: TextStyle(
                color: AppColors.textSecondaryDark,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Riwayat Pencarian'),
        content: const Text('Yakin ingin menghapus semua riwayat pencarian?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('ifilm_search_history');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Riwayat pencarian dihapus'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 11,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
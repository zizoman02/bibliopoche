import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/settings/presentation/settings_state.dart';
import 'features/library/data/local_library_data_source.dart';
import 'features/library/data/library_repository_impl.dart';
import 'features/library/presentation/library_cubit.dart';

import 'features/settings/presentation/settings_cubit.dart';

void main() {
  runApp(const BiblioPocheApp());
}

class BiblioPocheApp extends StatelessWidget {
  const BiblioPocheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LibraryCubit(
            LibraryRepositoryImpl(LocalLibraryDataSource()),
          )..loadLibrary(),
        ),
        BlocProvider(
          create: (_) => SettingsCubit()..loadSettings(),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'BiblioPoche',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}

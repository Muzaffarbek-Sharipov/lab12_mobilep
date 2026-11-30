import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await FavouritesDb.open(factory: kIsWeb ? databaseFactoryFfiWeb : null);
  runApp(PeopleBookApp(settings: SettingsStore(prefs), favourites: db));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings, required this.favourites});

  final SettingsStore settings;
  final FavouritesDb favourites;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
        RepositoryProvider.value(value: favourites),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (c) => SettingsCubit(c.read<SettingsStore>())),
          BlocProvider(
            create: (c) => PeopleCubit(c.read<PeopleApi>(), c.read<SettingsStore>())..load(),
          ),
          BlocProvider(create: (c) => FavouritesCubit(c.read<FavouritesDb>())..load()),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          buildWhen: (a, b) => a.darkMode != b.darkMode,
          builder: (context, s) => MaterialApp(
            title: 'People Book',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            darkTheme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark),
            themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        ),
      ),
    );
  }
}

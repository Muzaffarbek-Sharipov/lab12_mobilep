import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/person_tile.dart';
import '../widgets/star_button.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavouritesScreen()),
            ),
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
            child: const Text('Settings'),
          ),
        ],
      ),
      // theme changes alone don't need new people, everything else does (reset included)
      body: BlocListener<SettingsCubit, Settings>(
        listenWhen: (a, b) =>
            a.darkMode == b.darkMode ||
            a.pageSize != b.pageSize ||
            !listEquals(a.nationalities, b.nationalities),
        listener: (context, _) => context.read<PeopleCubit>().load(),
        child: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleInitial() || PeopleLoading() => const Center(child: CircularProgressIndicator()),
            PeopleError(:final message) => ErrorView(
              message,
              onRetry: () => context.read<PeopleCubit>().retry(),
            ),
            PeopleLoaded() => _PeopleList(state),
          },
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList(this.state);

  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PeopleCubit>();
    final people = state.people;

    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: people.length + 1,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          if (i == people.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: state.loadingMore ? null : cubit.loadMore,
                child: state.loadingMore
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Load more (${people.length} shown)'),
              ),
            );
          }
          final person = people[i];
          return PersonTile(
            person,
            trailing: StarButton(person),
            onTap: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(person))),
          );
        },
      ),
    );
  }
}

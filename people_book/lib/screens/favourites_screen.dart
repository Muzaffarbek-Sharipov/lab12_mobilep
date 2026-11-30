import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/person_tile.dart';
import '../widgets/star_button.dart';
import 'details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavouritesCubit>();

    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FavouritesCubit, FavouritesState>(
          builder: (context, s) =>
              Text(s is FavouritesLoaded ? 'Favourites (${s.count})' : 'Favourites'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextFormField(
              initialValue: switch (cubit.state) {
                FavouritesLoaded(:final query) => query,
                _ => '',
              },
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by first or last name',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: cubit.search,
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(child: CircularProgressIndicator()),
                FavouritesError(:final message) => ErrorView(message, onRetry: cubit.load),
                FavouritesLoaded() => _List(state),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.state);

  final FavouritesLoaded state;

  @override
  Widget build(BuildContext context) {
    if (state.count == 0) {
      return const Center(child: Text('No favourites yet. Tap the star on a person.'));
    }

    final people = state.shown;
    return ListView(
      children: [
        _Stats(state),
        if (people.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text('Nobody matches "${state.query}".')),
          ),
        for (final p in people)
          Dismissible(
            key: ValueKey(p.uuid),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red.shade400,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => context.read<FavouritesCubit>().remove(p.uuid),
            child: PersonTile(
              p,
              note: p.note,
              trailing: StarButton(p),
              onTap: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(p))),
            ),
          ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats(this.state);

  final FavouritesLoaded state;

  @override
  Widget build(BuildContext context) {
    final avg = state.averageAge;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (avg != null) Text('Average age ${avg.toStringAsFixed(1)} · '),
          for (final n in state.byNat)
            Chip(label: Text('${n.nat} ${n.count}'), visualDensity: VisualDensity.compact),
        ],
      ),
    );
  }
}

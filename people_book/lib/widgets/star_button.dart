import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class StarButton extends StatelessWidget {
  const StarButton(this.person, {super.key});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavouritesCubit, FavouritesState, bool>(
      selector: (s) => s.uuids.contains(person.uuid),
      builder: (context, starred) => IconButton(
        tooltip: starred ? 'Remove from favourites' : 'Add to favourites',
        icon: Icon(starred ? Icons.star : Icons.star_border, color: starred ? Colors.amber : null),
        onPressed: () => context.read<FavouritesCubit>().toggle(person),
      ),
    );
  }
}

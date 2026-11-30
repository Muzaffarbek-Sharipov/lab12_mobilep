import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/avatar.dart';
import '../widgets/star_button.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.person, {super.key});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final p = person;
    final b = p.birthday;
    final birthday =
        '${b.day.toString().padLeft(2, '0')}.${b.month.toString().padLeft(2, '0')}.${b.year}';

    return Scaffold(
      appBar: AppBar(title: Text(p.fullName), actions: [StarButton(p)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Avatar(p.picture, size: 140)),
          const SizedBox(height: 12),
          Center(child: Text(p.fullName, style: Theme.of(context).textTheme.headlineSmall)),
          const SizedBox(height: 16),
          _Row(Icons.email_outlined, p.email),
          _Row(Icons.phone_outlined, p.phone),
          _Row(Icons.home_outlined, '${p.city}, ${p.postcode}\n${p.country} (${p.nat})'),
          _Row(Icons.cake_outlined, '$birthday · ${p.age} years'),
          _Row(Icons.place_outlined, '${p.latitude}, ${p.longitude}'),
          if (p.idValue != null) _Row(Icons.badge_outlined, p.idValue!),
          _NoteRow(p.uuid),
        ],
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow(this.uuid);

  final String uuid;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final fav = state is FavouritesLoaded ? state.byUuid(uuid) : null;
        if (fav == null) return const SizedBox.shrink();

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.sticky_note_2_outlined),
          title: Text(fav.note ?? 'No note yet'),
          trailing: IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit note',
            onPressed: () => _editNote(context, fav.note),
          ),
        );
      },
    );
  }

  Future<void> _editNote(BuildContext context, String? current) async {
    final cubit = context.read<FavouritesCubit>();
    final controller = TextEditingController(text: current);
    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Note'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(hintText: 'Met at the conference...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note != null) await cubit.saveNote(uuid, note);
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(leading: Icon(icon), title: Text(text), contentPadding: EdgeInsets.zero);
  }
}

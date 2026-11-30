import 'package:flutter/material.dart';

import '../models/person.dart';
import 'avatar.dart';

class PersonTile extends StatelessWidget {
  const PersonTile(this.person, {super.key, this.onTap, this.trailing, this.note});

  final Person person;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final place = '${person.city}, ${person.country} · ${person.nat}';
    return ListTile(
      leading: Avatar(person.thumbnail),
      title: Text(person.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(note == null ? place : '$place\n$note'),
      isThreeLine: note != null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}

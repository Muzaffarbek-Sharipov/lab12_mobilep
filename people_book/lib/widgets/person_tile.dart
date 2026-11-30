import 'package:flutter/material.dart';

import '../models/person.dart';
import 'avatar.dart';

class PersonTile extends StatelessWidget {
  const PersonTile(this.person, {super.key, this.onTap, this.trailing});

  final Person person;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Avatar(person.thumbnail),
      title: Text(person.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

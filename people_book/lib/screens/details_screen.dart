import 'package:flutter/material.dart';

import '../models/person.dart';
import '../widgets/avatar.dart';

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
      appBar: AppBar(title: Text(p.fullName)),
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
        ],
      ),
    );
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

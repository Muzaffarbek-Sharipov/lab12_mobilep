import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person person(String uuid, String first, String last, {String nat = 'GB'}) => Person(
  uuid: uuid,
  firstName: first,
  lastName: last,
  email: '$first@example.com',
  phone: '000',
  city: 'Leeds',
  country: 'United Kingdom',
  postcode: 'LS1 1AA',
  nat: nat,
  age: 30,
  thumbnail: 't.jpg',
  picture: 'p.jpg',
  birthday: DateTime.utc(1995, 3, 14),
  latitude: -69.8246,
  longitude: 12.5,
);

void main() {
  sqfliteFfiInit();
  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  test('newest first and no duplicates', () async {
    await db.add(person('a', 'Amelia', 'Clarke'), savedAt: DateTime(2026, 1, 1));
    await db.add(person('b', "Liam", "O'Brien", nat: 'IE'), savedAt: DateTime(2026, 1, 2));

    final all = await db.all();
    expect(all.map((p) => p.uuid), ['b', 'a']);
    expect(all.last.birthday, DateTime.utc(1995, 3, 14));
    expect(all.last.latitude, -69.8246);
    expect(all.last.idValue, isNull);

    await db.add(person('a', 'Amelia', 'Clarke'));
    expect(await db.count(), 2);
    expect((await db.search("o'bri")).single.uuid, 'b');
  });

  test('remove and notes', () async {
    await db.add(person('a', 'Amelia', 'Clarke'));
    await db.updateNote('a', 'Met in Leeds');
    expect((await db.all()).single.note, 'Met in Leeds');

    await db.remove('a');
    expect(await db.isFavourite('a'), isFalse);
    expect(await db.count(), 0);
  });

  test('upgrade from version 1 keeps rows and adds note', () async {
    final dir = await Directory.systemTemp.createTemp('people_book');
    final path = '${dir.path}/v1.db';
    final raw = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (d, _) => d.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL, last_name TEXT NOT NULL,
            email TEXT NOT NULL, phone TEXT NOT NULL, city TEXT NOT NULL, country TEXT NOT NULL,
            postcode TEXT NOT NULL, nat TEXT NOT NULL, age INTEGER NOT NULL,
            thumbnail TEXT NOT NULL, picture TEXT NOT NULL, birthday TEXT NOT NULL,
            latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT,
            saved_at INTEGER NOT NULL
          )'''),
      ),
    );
    final row = person('old', 'Noah', 'Walker').toMap()..remove('note');
    await raw.insert('favourites', {...row, 'saved_at': 1});
    await raw.close();

    final upgraded = await FavouritesDb.open(factory: databaseFactoryFfi, path: path);
    expect((await upgraded.all()).single.uuid, 'old');
    await upgraded.updateNote('old', 'still here');
    expect((await upgraded.all()).single.note, 'still here');
    await upgraded.close();
    await dir.delete(recursive: true);
  });
}

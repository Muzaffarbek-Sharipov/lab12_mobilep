import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture parses into three people', () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync());
    final page = PeoplePage.fromJson(json as Map<String, dynamic>);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    for (final p in page.people) {
      expect(p.postcode, isA<String>());
      expect(p.latitude, isA<double>());
      expect(p.longitude, isA<double>());
    }
    expect(page.people.first.fullName, 'Douglas Cruz');
    expect(page.people.first.latitude, 87.3217);
  });

  test('int postcode and null id value do not crash', () {
    final person = Person.fromJson({
      'name': {'title': 'Mr', 'first': 'Jan', 'last': 'Smit'},
      'location': {
        'city': 'Utrecht',
        'country': 'Netherlands',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '12.5'},
      },
      'email': 'jan@example.com',
      'login': {'uuid': 'abc-123'},
      'dob': {'date': '1990-05-01T10:00:00.000Z', 'age': 35},
      'phone': '555-1234',
      'id': {'name': '', 'value': null},
      'picture': {'large': 'l.jpg', 'medium': 'm.jpg', 'thumbnail': 't.jpg'},
      'nat': 'NL',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
    expect(person.birthday.year, 1990);
  });
}

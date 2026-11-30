import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('error body with status 200 throws ApiException', () {
    final api = PeopleApi(client: MockClient((_) async => http.Response('{"error": "down"}', 200)));

    expect(
      api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'down')),
    );
  });
}

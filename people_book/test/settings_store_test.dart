import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('empty store gives the defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    expect(store.seed, isNotEmpty);
    expect(store.seed, store.seed);
  });

  test('values are read back by a second store', () async {
    SharedPreferences.setMockInitialValues({});
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['US', 'GB']);
    await first.setDarkMode(true);

    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.pageSize, 50);
    expect(second.nationalities, ['US', 'GB']);
    expect(second.darkMode, isTrue);

    await second.reset();
    expect(second.pageSize, 20);
    expect(second.nationalities, isEmpty);
  });
}

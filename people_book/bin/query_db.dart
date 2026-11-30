// ignore_for_file: avoid_print, depend_on_referenced_packages
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// dart run bin/query_db.dart people_book.db "SELECT nat, COUNT(*) FROM favourites GROUP BY nat"
Future<void> main(List<String> args) async {
  if (args.length < 2) {
    print('usage: dart run bin/query_db.dart <file.db> "<sql>"');
    return;
  }
  sqfliteFfiInit();
  final db = await databaseFactoryFfi.openDatabase(args[0]);
  final rows = await db.rawQuery(args[1]);
  if (rows.isNotEmpty) print(rows.first.keys.join(' | '));
  for (final r in rows) {
    print(r.values.join(' | '));
  }
  await db.close();
}

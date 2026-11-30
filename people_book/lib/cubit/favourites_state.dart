import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();

  Set<String> get uuids => const {};
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.all,
    required this.shown,
    required this.count,
    this.query = '',
    this.byNat = const [],
    this.averageAge,
  });

  final List<Person> all;
  final List<Person> shown;
  final int count;
  final String query;
  final List<NatCount> byNat;
  final double? averageAge;

  @override
  Set<String> get uuids => {for (final p in all) p.uuid};

  Person? byUuid(String uuid) {
    for (final p in all) {
      if (p.uuid == uuid) return p;
    }
    return null;
  }
}

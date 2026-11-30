# Lab 12 notes – People Book

## Part 1

**Same seed twice?** Yes. With `seed=lab12` both runs printed Douglas, Ibralina and ایلیا in the same order.
Without a seed every run gave different people (Sofía, Afanasiy, Monique and then Nojus, Soumyashree, Iben).
The seed is what makes the data repeatable: page 2 only makes sense if it is page 2 of the same list, and a test
or a fixture is only useful if the same request gives the same answer.

**people.json**
- Nested two levels deep: `location.street`, `location.coordinates`, `location.timezone` (inside `location`, inside the person).
- A number sent as a string: `location.coordinates.latitude` is `"87.3217"`, same for `longitude` and `timezone.offset`.
- Unique id: `login.uuid`, for example `42f5dc11-3943-49d6-8f79-581949b5c22f`. `id.value` is not usable, it can be `null` (the Iranian person has `{"name": "", "value": null}`).

**Postcode types with `nat=us,gb,nl`:** US gives `int`, GB and NL give `String` (they have letters in them). So one field has two types.

**`gender=female` with a seed:** it was not respected. With `seed=lab12` I got `male, male, female, female, male`.
The seed decides the people, the filter is ignored. Without the seed the filter works (8 out of 8 were female).

**No `total` in `info`:** there is only `seed`, `results`, `page`, `version`. The API never says how many people exist
(it can generate as many as you want), so the Load more button can not know when to stop and can not show "20 of 300".
It just asks for the next page every time.

## Part 2

**`as double` on `"-69.8246"`:** it throws `type 'String' is not a subtype of type 'double' in type cast`.
`as` does not convert anything, it only checks the type. The right call is `double.parse(...)`. I use
`double.parse(coords['latitude'].toString())` so it also works if one day the API sends a real number.

**Ignoring `login.password` and the hashes:** a model should only read what the app uses. Every extra key is
one more thing that can change type or disappear and crash the parser, and passwords are data we should not even
hold in memory or save to the database by accident. Less fields also means less to test.

## Part 3

**Retry keeps the seed, refresh changes it.** Retry is for "the request failed, try the same thing again", so the
user expects the same list they were about to see, and the next pages still match. Pull to refresh means "give me
something new", so it needs a new seed, otherwise the API would answer with exactly the same people.

**No second request for details.** In Lab 11 the list endpoint returned a short version of each product and the
full product (reviews etc.) was only at `/products/{id}`. randomuser.me returns every field of a person in the
list already, and it has no endpoint to get one person by id at all. So the `Person` we already hold is the full
record and we just pass it to the details screen.

## Part 4

**Belongs in shared_preferences or not**
- Theme: yes. One small bool, read on every start before the first frame.
- Login token: no. Preferences are a plain unencrypted file, anyone with root or a backup can read it. A token goes in secure storage (Keystore / Keychain, e.g. flutter_secure_storage).
- 500 favourite people: no. That is structured data that we want to sort, search and count, and the whole prefs file is loaded into memory at start. That is what SQLite is for.
- The last seed: yes. It is one short string and the app needs it at start to show the same people again.

**Misspelled key in one getter:** the compiler says nothing, a key is just a `String`. The getter reads a key that
was never written, gets `null` and returns the default. So the user changes the setting, it looks saved, but after a
restart it is back to default. That is why the keys are `static const` and used in both getter and setter.

**Where the values are on Android:** `/data/data/<package>/shared_prefs/FlutterSharedPreferences.xml`. It is an XML
file, every key gets the `flutter.` prefix, for example `<boolean name="flutter.dark_mode" value="true" />`,
`<long name="flutter.page_size" value="50" />`, `<string name="flutter.seed">...</string>`. The string list is stored
as a string with a special prefix in front of the encoded list.

**What I actually saw (Chrome):** on web the values are in `localStorage` (DevTools, Application tab, Local Storage).
Every key has the `flutter.` prefix and the value is JSON text:
`flutter.dark_mode = true`, `flutter.page_size = 10`, `flutter.nationalities = []`, `flutter.seed = "1796014281976"`.

**Uninstall and install again:** the settings are gone. The prefs file lives in the app's private folder and is
deleted together with the app (unless Android auto backup restores it). In Chrome the same thing is "Clear site data": settings and favourites are gone.

## Part 5

**Column types (T16):** `birthday TEXT` as ISO 8601 (`1974-12-25T11:12:23.781Z`). SQLite has no date type, and
ISO text sorts in the right order, `DateTime.parse` reads it back and I can read it myself in App Inspection.
An `INTEGER` with milliseconds would also work but is not readable. `latitude` / `longitude` are `REAL`,
`id_value` is `TEXT` without `NOT NULL` because some nationalities send `null`. `note` is `TEXT`, nullable.

**Search with interpolation and `O'Brien`:** with `"first_name LIKE '%$text%'"` the quote in `O'Brien` closes the
string literal and the query becomes `... LIKE '%O'Brien%'` which is a syntax error (`near "Brien"`), so the search
crashes. And somebody could type `' OR 1=1 --` and change the query. With `LIKE ?` and `whereArgs` the value is
sent separately from the SQL text, SQLite never parses it as SQL, so `O'Brien` is just text and it is found
(there is a test for this in `favourites_db_test.dart`).

**`no such column` after T16:** `onCreate` only runs when the database file does not exist. The phone already had
`people_book.db` from before, with the old table, and the version was still 1, so nothing ran and the new columns
are missing. Two fixes: uninstall the app / clear its data (the file is deleted and `onCreate` runs again), or raise
the version and add the columns in `onUpgrade` with `ALTER TABLE`. Only the second one is OK for real users,
uninstalling deletes all their favourites. That is exactly what I did for `note` in version 2.

**Why the whole person and not only the uuid:** the API can not return a person by uuid, and without the seed and
page you can not find them again. The favourites screen also has to work offline. So the row must hold everything
the screens need.

**`SELECT nat, COUNT(*) FROM favourites GROUP BY nat`:** I run the app in Chrome (I have an iPhone and no Android
Studio), so no App Inspection. The same query runs inside the app for the stats on the favourites screen. With my
4 favourites:

```
nat | COUNT(*)
GB  | 2
CH  | 1
ES  | 1
```

For a db file `dart run bin/query_db.dart <file.db> "<sql>"` runs any query from the terminal.

The same query is used in the app for the statistics chips on the favourites screen (stretch goal 2, together
with `AVG(age)`).

## Checkpoint questions

**1. One person from the response to the screen after a restart without network.**
- `PeopleApi._get` (`lib/data/people_api.dart`): HTTP body bytes → `String` (utf8) → `Map<String, dynamic>` with `jsonDecode`.
- `PeoplePage.fromJson` / `Person.fromJson` (`lib/models/`): the `results` list → `List<Person>`, nested `name`, `location`, `dob` etc. are flattened into one `Person`.
- `PeopleCubit.load` (`lib/cubit/people_cubit.dart`) → `PeopleLoaded` state → `PeopleScreen` draws a `PersonTile`.
- Tap the star → `FavouritesCubit.toggle` → `FavouritesDb.add` (`lib/data/favourites_db.dart`): `Person.toMap()` gives a flat `Map<String, Object?>` + `saved_at`, inserted as one row in `favourites`.
- Restart, no internet: `main` opens the db, `FavouritesCubit.load` → `FavouritesDb.all()` → `List<Map<String, Object?>>` rows → `Person.fromMap` → `FavouritesLoaded` state → `FavouritesScreen` draws the tiles. The network is never touched. (Only the photo would not load, the `errorBuilder` shows an icon.)

**2. Three places for data.**
- Network (randomuser.me): fresh people. It can not live in prefs or SQLite because it is new every time and unlimited, and the app should not ship with thousands of fake people.
- shared_preferences: theme, page size, nationalities, seed. Few small values that are needed before the first frame, a table and SQL would be too much; and they are not records you search.
- SQLite: favourites. Many structured records that we sort (`saved_at DESC`), search (`LIKE ?`), count and group; prefs has no queries and loads everything into memory, and the network can not store anything.

**3. `seed` and `page`.** The seed picks one endless, fixed list of people, `page` + `results` pick which slice of it.
Same seed + page 2 is always the same second page, so Load more continues the list instead of giving random people.
The app saves the seed so after a restart the user sees the same people as before, and pull to refresh saves a new one.

**4. `onCreate` / `onUpgrade`.** `onCreate` runs once, when the database file does not exist yet (first start or
after reinstall). `onUpgrade` runs when the file exists and its stored version is lower than the `version` in
`openDatabase`, with old and new version, so you can migrate step by step. If the fix for a schema change is
"reinstall", the user loses all data in the database (all favourites and notes) and the settings too.

**5. `?` and constant keys.** Values through `?` so they are never parsed as SQL: it prevents SQL injection and the
crash on a name with a quote like `O'Brien`. Preference keys are constants so the getter and setter always use the
same string: it prevents the silent bug where you save under `page_size` and read `pageSize`, get `null`, and the
setting "forgets" itself after a restart without any error.

## Something I found while testing

`login.uuid` is not really unique. With the same seed, the person at position 1 always gets the same uuid,
whatever `nat` is. `seed=abc` gives Laura (IE), with `nat=gb` it gives Leah (GB) and with `nat=us` Loretta (US),
all three with uuid `9f07341f-...`. So after I starred people and then changed the nationalities, other people
in the new list showed a star. Fix: changing the nationalities also saves a new seed, so it is a new list with
new uuids.

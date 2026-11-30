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
The seed decides the people, the filter is ignored. Without the seed the filter works.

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

**Uninstall and install again:** the settings are gone. The prefs file lives in the app's private folder and is
deleted together with the app (unless Android auto backup restores it).

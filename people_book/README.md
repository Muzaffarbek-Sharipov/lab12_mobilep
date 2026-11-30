# People Book

Lab 12 – random people from [randomuser.me](https://randomuser.me), settings in shared_preferences and
favourites in SQLite.

- **People** – list with pull to refresh (new seed) and Load more (next page of the same seed), tap for details
- **Favourites** – stored in SQLite, works offline, search, swipe to delete, notes, stats per nationality
- **Settings** – dark mode, page size, nationalities, reset; all kept after restart

```
flutter pub get
flutter run -d chrome
flutter test
```

On Windows the database tests need `sqlite3.dll` (from sqlite.org) in the project root if it is not found.

The app runs in Chrome too: on web, SQLite runs as WebAssembly (`sqflite_common_ffi_web`, files
`web/sqlite3.wasm` and `web/sqflite_sw.js`) and shared_preferences uses `localStorage`.

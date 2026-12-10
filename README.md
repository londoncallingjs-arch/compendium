# COMPENDIUM

**ARCANA · NATURA · FOLKLORE**  
*A Personal Archive of Hidden Knowledge*

Private, local-first Flutter app for collecting rituals, materials, folklore, recipes, projects and personal notes.

## Implemented in the current foundation
- Dark visual identity: black, midnight blue, muted dove blue, antique gold and warm cream
- Offline-first SQLite archive with a database upgrade path
- Editable records for rituals, materials, oils/liquids, DIY projects, knowledge, imports and journal entries
- Structured fields for intention, materials/ingredients, instructions, tradition/origin, safety notes, personal notes and sources
- Material group catalogue starter, including plants, minerals, insects/spider webs, animal remains, earth, water, wax, ash, objects and natural phenomena
- Search across core entry text and source fields
- Filters for favorites, owned items, wishlist and physical-grimoire transfer
- Entry status tracking and physical book/page references
- Original text/transcript import saved locally
- JSON backup export and restore, including attached photo files
- Local photo attachments for archive entries and field observations
- Linked source archive for entries and recipes
- Recipe records with links to material-lexicon entries
- Inventory quantity, storage-location and replenishment tracking
- Observation diary with date, location, weather, notes and linked material entries
- Online search via DuckDuckGo, an integrated web reader and manual source capture

## Not implemented yet
- Custom user-defined categories and advanced category management
- Automatic transcript-to-entry structuring and translation
- Automated release-build verification (the available checks are manual and do not build a release APK)

## Build
Requires Flutter 3.x and Android tooling:
```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

All core entries are stored locally on the device. Create and store regular JSON backups before reinstalling the app or moving to another device.

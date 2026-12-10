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
- JSON backup export/share and restore from a selected backup file
- Inventory quantity and storage-location fields

## Not implemented yet
- Automated internet research and source extraction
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

All core entries are stored locally on the device. Until export/backup exists, do not uninstall the app without backing up its app data.

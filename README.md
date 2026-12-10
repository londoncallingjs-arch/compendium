# COMPENDIUM

**ARCANA · NATURA · FOLKLORE**  
*A Personal Archive of Hidden Knowledge*

A private, local-first Flutter app for collecting and connecting knowledge about rituals, materials, folklore, recipes, projects and personal notes.

## Current foundation

- Dark and light themes with black, midnight blue, dove blue, antique gold and warm cream
- Offline-first SQLite storage
- Editable records for rituals, materials, oils/liquids, DIY projects, knowledge, imports and journal entries
- Structured notes for intention, materials, method, tradition, safety, inventory and storage
- Material catalogue covering plants, minerals, insects, animal remains, earth, water, wax, ash, personal objects and natural phenomena
- Search, favorites, inventory status and physical-grimoire transfer tracking
- Links between archive entries, recipes and source records
- Recipe collection with linked material records and availability overview
- Source archive for books, websites, videos, transcripts and oral traditions
- Online search results and an in-app reading view
- Observation diary with dates, locations and photo attachments
- Material usage history and replenishment list
- JSON backup and restore, including supported photo attachments
- Backup restore merges records by stable content identity and remaps local IDs before restoring links
- Photo edits are staged until save; canceled edits preserve original files and discard newly copied files
- Deleting archive records cleans up dependent usage, recipe/source links and unreferenced photos

## Data and privacy

Core archive data is stored locally on the device. Online research requires an internet connection and sends the search query to the search provider. There is no account login or cloud synchronization in the current app foundation.

Create and store a backup before uninstalling the app or moving to another device. Restore adds or updates records from a COMPENDIUM backup; it is not a cloud sync service.

## Development checks

With Flutter and Android tooling installed:

```sh
flutter pub get
flutter analyze
flutter test
```

These commands do not build an APK. APK creation is a separate, manual step and should only be started intentionally:

```sh
flutter build apk --debug
```

The repository's GitHub Actions workflows are manual-dispatch only and run checks without building an APK. The Codemagic YAML defines a build workflow; account-level Codemagic trigger settings must be checked separately in Codemagic.

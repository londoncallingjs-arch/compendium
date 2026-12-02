# COMPENDIUM

**ARCANA · NATURA · FOLKLORE**  
*A Personal Archive of Hidden Knowledge*

Private, local-first Flutter app for collecting rituals, materials, folklore, recipes, projects and personal notes.

## Initial foundation
- Black, midnight-blue, muted dove-blue, antique-gold and warm-cream visual identity
- Offline-first SQLite storage
- Editable records for rituals, materials, oils/liquids, DIY projects and knowledge
- Search, favorites and physical-grimoire transfer tracking
- Original text/transcript import and private journal
- No accounts, ads, embedded API keys or mandatory paid services

## Current status
This is the initial source-code foundation, not a finished product or APK. Automated internet research, backup/export, images and advanced inventory features are not implemented yet. Future research must separate documented facts, folklore, modern interpretations and personal meaning, and retain source links.

## Build
Requires Flutter 3.x and Android tooling:
```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

All core entries are stored locally on the device. Until export/backup exists, do not uninstall the app without backing up its app data.

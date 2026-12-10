import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:compendium/main.dart';

void main() {
  group('COMPENDIUM catalog', () {
    test('contains the expected entry types', () {
      expect(kinds, containsAll(['Ritual', 'Material', 'Wissen', 'Import', 'Journal']));
      expect(kinds.toSet().length, kinds.length, reason: 'Entry types should not be duplicated.');
    });

    test('material catalog includes common groups', () {
      expect(materialGroups, containsAll([
        'Pflanzen & Kräuter',
        'Kerzen, Wachs & Dochte',
        'Steine, Kristalle & Mineralien',
        'Wasser, Eis & Schnee',
      ]));
      expect(materialGroups.toSet().length, materialGroups.length,
          reason: 'Material groups should not be duplicated.');
    });

    test('entry states include ownership and grimoire transfer options', () {
      expect(inventoryStates, containsAll(['Unbekannt', 'Besitze ich', 'Möchte ich haben']));
      expect(entryStatuses, contains('Ins Grimoire übertragen'));
    });
  });

  group('backup and photo safety helpers', () {
    test('accepts only COMPENDIUM backup documents with an entries list', () {
      expect(isValidCompendiumBackup({'format':'COMPENDIUM_BACKUP','entries':[]}), isTrue);
      expect(isValidCompendiumBackup({'format':'OTHER','entries':[]}), isFalse);
      expect(isValidCompendiumBackup({'format':'COMPENDIUM_BACKUP','entries':{}}), isFalse);
      expect(isValidCompendiumBackup(null), isFalse);
    });

    test('photo removal is staged and keeps paths still selected', () {
      expect(removedPhotoPaths(['old-a.jpg','old-b.jpg'], ['old-b.jpg','new-c.jpg']), ['old-a.jpg']);
      expect(removedPhotoPaths(['same.jpg'], ['same.jpg']), isEmpty);
    });
  });

  group('lunar phase calculation', () {
    test('returns normalized values for a known date', () {
      final phase = LunarPhaseData.calculate(DateTime.utc(2026, 12, 11));

      expect(phase.elongation, inInclusiveRange(0, 360));
      expect(phase.illumination, inInclusiveRange(0, 1));
      expect(phase.ageDays, inInclusiveRange(0, 29.6));
      expect(phase.name, isNotEmpty);
    });
  });

  testWidgets('moon phase card shows phase and illumination', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: MoonPhaseCard()),
    ));

    expect(find.text('DER MOND HEUTE'), findsOneWidget);
    expect(find.textContaining('% beleuchtet'), findsOneWidget);
  });
}

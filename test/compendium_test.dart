import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:compendium/main.dart';
import 'package:compendium/core/backup_validation.dart';
import 'package:compendium/core/lunar_phase.dart';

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
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':1,
        'entries':[{'title':'Rose','kind':'Material','photos':'[]'}],
        'observations':[{'observed_at':'2026-12-11','photos':'["/photos/a.jpg"]'}],
        'recipes':[{'title':'Öl','recipe_type':'Öle'}],
        'sources':[{'title':'Herbarium'}],
      }), isTrue);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'title':'','kind':'Material'}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'title':'Rose','kind':'Material','photos':'not-json'}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[],
        'observations':[{'observed_at':'2026-12-11','photos':'[4]'}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[],
        'links':[{'source_id':'1','target_id':2}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':'1',
        'entries':[],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[],
        'source_links':[{'source_id':1,'target_id':2,'target_type':'unknown'}],
      }), isFalse);
    });

    test('rejects backups with missing, empty or corrupt photo payloads', () {
      const base={
        'format':'COMPENDIUM_BACKUP',
        'version':2,
        'entries':[{'title':'Rose','kind':'Material','photos':'["/photos/rose.jpg"]'}],
      };
      expect(isValidCompendiumBackup(base), isFalse);
      expect(isValidCompendiumBackup({
        ...base,
        'photo_files':{'/photos/rose.jpg':''},
      }), isFalse);
      expect(isValidCompendiumBackup({
        ...base,
        'photo_files':{'/photos/rose.jpg':'not-base64!'},
      }), isFalse);
      expect(isValidCompendiumBackup({
        ...base,
        'photo_files':{'/photos/rose.jpg':base64Encode([1,2,3])},
      }), isTrue);
    });

    test('rejects backup versions newer than the app supports', () {
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':3,
        'entries':[],
      }), isFalse);
    });

    test('photo removal is staged and keeps paths still selected', () {
      expect(removedPhotoPaths(['old-a.jpg','old-b.jpg'], ['old-b.jpg','new-c.jpg']), ['old-a.jpg']);
      expect(removedPhotoPaths(['same.jpg'], ['same.jpg']), isEmpty);
      expect(removedPhotoPaths(['a.jpg','a.jpg','b.jpg'], ['a.jpg']), ['b.jpg']);
      expect(removedPhotoPaths(<String>[], ['new.jpg']), isEmpty);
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

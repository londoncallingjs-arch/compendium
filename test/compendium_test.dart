import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:compendium/main.dart';
import 'package:compendium/core/backup_validation.dart';
import 'package:compendium/core/archive_constants.dart';
import 'package:compendium/data/research_service.dart';
import 'package:compendium/core/lunar_phase.dart';
import 'package:compendium/data/festival_repository.dart';
import 'package:compendium/data/collection_repository.dart';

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
      expect(inventoryStates, containsAll(['Unbekannt', 'Vorhanden', 'Wunschliste']));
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
        'observations':[{'observed_at':'2026-12-11','photos':'[]'}],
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

    test('rejects backups with broken or duplicate relationship IDs', () {
      final brokenEntryLink={
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'id':1,'title':'Rose','kind':'Material'}],
        'links':[{'source_id':1,'target_id':99}],
      };
      expect(isValidCompendiumBackup(brokenEntryLink), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'id':1,'title':'Rose','kind':'Material'},{'id':1,'title':'Rose copy','kind':'Material'}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'id':1,'title':'Rose','kind':'Material'}],
        'observations':[{'id':1,'observed_at':'2026-12-11','plant_entry_id':99}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'id':1,'title':'Rose','kind':'Material'}],
        'recipes':[{'id':2,'title':'Oil','recipe_type':'Öle','ingredient_entry_ids':'[99]'}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'id':1,'title':'Rose','kind':'Material'}],
        'sources':[{'id':3,'title':'Herbarium'}],
        'source_links':[{'source_id':3,'target_id':99,'target_type':'entry'}],
      }), isFalse);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[{'id':1,'title':'Rose','kind':'Material'}],
        'material_usage':[{'id':7,'entry_id':99,'used_at':'2026-12-11'}],
      }), isFalse);
    });

    test('accepts complete relationships within a backup', () {
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':2,
        'entries':[{'id':1,'title':'Rose','kind':'Material'},{'id':9,'title':'Salbei','kind':'Material'}],
        'observations':[{'id':4,'observed_at':'2026-12-11','plant_entry_id':1}],
        'recipes':[{'id':2,'title':'Öl','recipe_type':'Öle','ingredient_entry_ids':'[1]'}],
        'sources':[{'id':3,'title':'Herbarium'}],
        'links':[{'id':5,'source_id':1,'target_id':9}],
        'source_links':[
          {'id':6,'source_id':3,'target_id':1,'target_type':'entry'},
          {'id':7,'source_id':3,'target_id':2,'target_type':'recipe'},
        ],
        'material_usage':[{'id':8,'entry_id':1,'used_at':'2026-12-11'}],
      }), isTrue);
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

    test('keeps legacy version 1 backups without optional sections compatible', () {
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':1,
        'entries':[
          {'id':1,'title':'Rose','kind':'Material','photos':'[]'},
        ],
      }), isTrue);
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'entries':[
          {'id':1,'title':'Rose','kind':'Material','photos':'[]'},
        ],
      }), isTrue);
    });

    test('rejects legacy backups when a referenced photo has no payload', () {
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':1,
        'entries':[
          {'id':1,'title':'Rose','kind':'Material','photos':'["/old/rose.jpg"]'},
        ],
      }), isFalse);
    });

    test('rejects backup versions newer than the app supports', () {
      expect(isValidCompendiumBackup({
        'format':'COMPENDIUM_BACKUP',
        'version':8,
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

  group('online research result URL parsing', () {
    test('unwraps DuckDuckGo and Startpage redirect links', () {
      expect(
        ResearchService.resultUrlFromSearchLink(
          'https://duckduckgo.com/l/?uddg=https%3A%2F%2Fexample.org%2Farticle%3Fx%3D1',
        ),
        'https://example.org/article?x=1',
      );
      expect(
        ResearchService.resultUrlFromSearchLink(
          'https://www.startpage.com/sp/click?url=https%3A%2F%2Fexample.org%2Fherbs',
        ),
        'https://example.org/herbs',
      );
    });

    test('preserves ordinary result query parameters and rejects unsafe links', () {
      const ordinary = 'https://example.org/article?url=https%3A%2F%2Fcdn.example.org%2Ffile&target=chapter';
      expect(ResearchService.resultUrlFromSearchLink(ordinary), ordinary);
      expect(ResearchService.resultUrlFromSearchLink('javascript:alert(1)'), '');
      expect(ResearchService.resultUrlFromSearchLink('#result'), '');
      expect(ResearchService.resultUrlFromSearchLink('ftp://example.org/file'), '');
      expect(ResearchService.resultUrlFromSearchLink('https://user:pass@example.org/'), '');
    });
  });

  group('research relevance filtering', () {
    test('keeps results matching the requested subject', () {
      expect(
        ResearchService.relevanceScore('Rosa canina', 'Rosa canina – Pflanzenporträt', 'Botanische Beschreibung'),
        greaterThan(0),
      );
    });

    test('rejects results that only match broad unrelated profile terms', () {
      expect(
        ResearchService.relevanceScore('Rosa canina', 'Rosa – Symbolik', 'Allgemeiner Artikel über Pflanzen'),
        0,
      );
    });

    test('does not reject a clear single-word subject match', () {
      expect(
        ResearchService.relevanceScore('Amethyst', 'Amethyst: Mineralogische Eigenschaften', 'Quarzvarietät'),
        greaterThan(0),
      );
    });
  });

  group('intelligent research profiles', () {
    test('provides all seven distinct specialist profiles', () {
      expect(ResearchProfiles.all.map((profile) => profile.id).toSet(), {
        'plants_herbs', 'stones_minerals', 'resins_incense', 'oils_salts',
        'animal_materials', 'water_earth_found', 'folklore_symbolism',
      });
      expect(ResearchProfiles.all.every((profile) =>
        profile.queryTerms.isNotEmpty && profile.safetyTerms.isNotEmpty), isTrue);
    });

    test('suggests a profile from material categories', () {
      expect(ResearchProfiles.suggest('Pflanzen & Kräuter').id, 'plants_herbs');
      expect(ResearchProfiles.suggest('Steine, Kristalle & Mineralien').id, 'stones_minerals');
      expect(ResearchProfiles.suggest('Harze & Räucherstoffe').id, 'resins_incense');
      expect(ResearchProfiles.suggest('Öle & Salze').id, 'oils_salts');
      expect(ResearchProfiles.suggest('Federn & Knochen').id, 'animal_materials');
      expect(ResearchProfiles.suggest('Wasser, Eis & Schnee').id, 'water_earth_found');
    });

    test('flags profile-specific hazards and keeps evidence labels conservative', () {
      final plant = ResearchProfiles.byId('plants_herbs');
      expect(ResearchService.safetyFlags(plant, 'Potentially toxic; avoid during pregnancy'),
        containsAll(['toxic', 'pregnancy']));
      expect(ResearchService.evidenceTypeFor(
        plant, 'unknown.example', 'A traditional use described in folklore'),
        'traditional');
      expect(ResearchService.evidenceTypeFor(
        plant, 'unknown.example', 'A claim without evidence'),
        'unclassified');
    });
  });

  group('festival calendar', () {
    test('calculates approximate solar and lunar dates', () {
      final solar = FestivalDateCalculator.nextOccurrence(
        dateType: 'solar',
        dateValue: 'Wintersonnenwende',
        dateRule: 'Astronomischer Zeitpunkt der Wintersonnenwende',
        from: DateTime(2026, 12, 22),
      );
      expect(solar, DateTime(2027, 12, 21));

      final lunar = FestivalDateCalculator.nextOccurrence(
        dateType: 'lunar',
        dateValue: 'Neumond',
        dateRule: 'Nächster Neumond',
        from: DateTime(2026, 12, 11),
      );
      expect(lunar, isNotNull);
      final nextLunar = lunar!;
      expect(nextLunar.isAfter(DateTime(2026, 12, 11)), isTrue);
      expect(nextLunar.difference(DateTime(2026, 12, 11)).inDays, lessThan(31));
    });

    test('validates festival traditions, dates and archive links in backups', () {
      final valid = {
        'format':'COMPENDIUM_BACKUP','version':3,
        'entries':[{'id':1,'title':'Beifuß','kind':'Material'}],
        'sources':[{'id':2,'title':'Regionalgeschichte'}],
        'festival_traditions':[{'id':3,'name':'Nordisch','region':'Nordeuropa','description':'Tradition','created':'now','updated':'now'}],
        'festivals':[{'id':4,'name':'Julfest','tradition_id':3,'region':'Nord','date_type':'solar','date_value':'Wintersonnenwende','date_rule':'Solstitium','customs':'Licht','seasonal_background':'Winter','historical_context':'Historisch belegt','source_notes':'Quelle','created':'now','updated':'now'}],
        'festival_material_links':[{'id':5,'festival_id':4,'entry_id':1}],
        'festival_source_links':[{'id':6,'festival_id':4,'source_id':2}],
      };
      expect(isValidCompendiumBackup(valid), isTrue);
      final broken = Map<String,Object?>.from(valid);
      broken['festival_material_links'] = [{'id':5,'festival_id':404,'entry_id':1}];
      expect(isValidCompendiumBackup(broken), isFalse);
      final unsupported = Map<String,Object?>.from(valid)..['version']=8;
      expect(isValidCompendiumBackup(unsupported), isFalse);
    });
  });

  group('extended collection management', () {
    test('offers explicit stock and collection states', () {
      expect(CollectionRepository.statuses, containsAll(['Vorhanden','Wunschliste','Teilweise vorhanden','Aufgebraucht','Unbekannt']));
      expect(CollectionRepository.statuses.toSet().length, CollectionRepository.statuses.length);
    });
    test('validates collection lists, categories and entry membership in backup v4', () {
      final valid={'format':'COMPENDIUM_BACKUP','version':4,
        'entries':[{'id':1,'title':'Beifuß','kind':'Material','category':'Kräuter','inventory':'Vorhanden'}],
        'collection_lists':[{'id':2,'name':'Sommerkräuter','description':'Zum Sammeln','created':'now','updated':'now'}],
        'collection_list_entries':[{'id':3,'list_id':2,'entry_id':1,'added_at':'now'}],
        'custom_categories':[{'id':4,'name':'Wildkräuter','description':'','is_custom':1,'created':'now','updated':'now'}]};
      expect(isValidCompendiumBackup(valid),isTrue);
      final broken=Map<String,Object?>.from(valid)..['collection_list_entries']=[{'id':3,'list_id':99,'entry_id':1,'added_at':'now'}];
      expect(isValidCompendiumBackup(broken),isFalse);
      final brokenEntry=Map<String,Object?>.from(valid)..['collection_list_entries']=[{'id':3,'list_id':2,'entry_id':99,'added_at':'now'}];
      expect(isValidCompendiumBackup(brokenEntry),isFalse);
      final unsupported=Map<String,Object?>.from(valid)..['version']=8;
      expect(isValidCompendiumBackup(unsupported),isFalse);
    });
  });

  group('media recipes and local library backup', () {
    test('validates v5 through v7 backups, recipe illustrations and physical transfer metadata', () {
      final valid={
        'format':'COMPENDIUM_BACKUP','version':5,'entries':[],
        'recipes':[{'id':1,'title':'Mondwasser-Ritual','recipe_type':'Ritual-Rezept','best_time':'Vollmond','moon_phase':'Vollmond','weekday':'Montag','festival':'Samhain','platform':'TikTok','creator':'Kanal','original_url':'https://example.com','added_at':'2026-12-11','transcript':'Text','transferred_at':null,'physical_note':'Notiz','physical_book':'Hauptgrimoire','physical_page':'47','image_asset':'assets/illustrations/recipes/rose_oil.png'}],
        'library_books':[{'id':2,'title':'Pflanzenkunde','author':'A. Beispiel','file_path':'/books/pflanzen.pdf','file_type':'pdf','file_size':1000,'indexed_at':'now','created':'now','updated':'now'}],
        'library_book_chunks':[{'id':3,'book_id':2,'chapter':'Kapitel 1','page_number':4,'text_excerpt':'Beifuß','full_text':'Beifuß ist eine Pflanze.'}],
      };
      expect(isValidCompendiumBackup(valid),isTrue);
      final v6=Map<String,Object?>.from(valid)..['version']=6;
      expect(isValidCompendiumBackup(v6),isTrue);
      final v7=Map<String,Object?>.from(valid)..['version']=7;
      expect(isValidCompendiumBackup(v7),isTrue);
      final broken=Map<String,Object?>.from(valid)..['library_book_chunks']=[{'id':3,'book_id':99,'chapter':'Kapitel','page_number':1,'text_excerpt':'Text','full_text':'Text'}];
      expect(isValidCompendiumBackup(broken),isFalse);
      final unsupported=Map<String,Object?>.from(valid)..['version']=8;
      expect(isValidCompendiumBackup(unsupported),isFalse);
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

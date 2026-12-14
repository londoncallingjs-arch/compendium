import 'package:sqflite/sqflite.dart';
import 'material_profiles.dart';

/// Additive offline starter catalog. Existing entries are never updated or deleted.
class MaterialCatalog {
  static const Map<String, List<String>> _groups = {
    'Kräuter und Wildpflanzen': [
      'Lavendel','Echte Kamille','Ringelblume','Rosmarin','Echter Salbei',
      'Pfefferminze','Zitronenmelisse','Brennnessel','Löwenzahn','Schafgarbe',
      'Thymian','Spitzwegerich','Breitwegerich','Gundermann','Giersch',
      'Vogelmiere','Gänseblümchen','Wiesen-Sauerampfer','Wilde Möhre','Wegwarte',
      'Echtes Johanniskraut','Wermut','Beifuß','Königskerze','Malve',
      'Holunderblüten','Waldmeister','Echte Schlüsselblume','Wiesensalbei','Ehrenpreis',
      'Taubnessel','Hirtentäschel','Schöllkraut','Schwarzer Holunder','Wilde Karde',
      'Bärlauch','Wilder Dost','Echter Ysop','Bohnenkraut','Estragon',
    ],
    'Bäume und Sträucher': [
      'Birke','Stieleiche','Rotbuche','Gemeine Hasel','Schwarzer Holunder',
      'Weißdorn','Schlehe','Vogelbeere','Wildrose','Hundsrose',
      'Weide','Linde','Ahorn','Kastanie','Fichte',
      'Kiefer','Tanne','Lärche','Wacholder','Eberesche',
      'Holunder','Heckenrose','Brombeere','Himbeere','Heidelbeere',
      'Preiselbeere','Schwarze Johannisbeere','Rote Johannisbeere','Sanddorn','Hartriegel',
    ],
    'Blüten, Blätter und Zierpflanzen': [
      'Rose','Jasmin','Veilchen','Flieder','Mohn',
      'Sonnenblume','Kornblume','Margerite','Schafgarbenblüte','Cosmea',
      'Stockrose','Dahlie','Iris','Narzisse','Schneeglöckchen',
      'Gänseblümchenblüte','Holunderblüte','Lindenblüte','Hibiskus','Lavendelblüte',
    ],
    'Gewürze und Küchenpflanzen': [
      'Ceylon-Zimt','Gewürznelke','Schwarzer Pfeffer','Koriander','Kreuzkümmel',
      'Fenchel','Anis','Kardamom','Kurkuma','Ingwer',
      'Muskatnuss','Sternanis','Vanille','Safran','Paprika',
      'Oregano','Majoran','Basilikum','Dill','Petersilie',
      'Schnittlauch','Lorbeer','Kümmel','Bockshornklee','Senf',
    ],
    'Früchte, Beeren und Samen': [
      'Hagebutte','Holunderbeere','Brombeere','Himbeere','Heidelbeere',
      'Schlehe','Weißdornfrucht','Sanddornbeere','Wacholderbeere','Eichel',
      'Buchecker','Haselnuss','Walnuss','Mandel','Mohnsamen',
      'Leinsamen','Kürbiskerne','Sonnenblumenkerne','Flohsamen','Kakaobohne',
    ],
    'Wurzeln und Rinden': [
      'Löwenzahnwurzel','Klettenwurzel','Baldrianwurzel','Ingwerwurzel','Kurkuma-Rhizom',
      'Eichenrinde','Weidenrinde','Birkenrinde','Zimtrinde','Süßholzwurzel',
    ],
    'Moose, Flechten und Pilze': [
      'Isländisches Moos','Frauenhaarmoos','Torfmoos','Schlafmoos','Eichenmoos',
      'Judasohr','Zunderschwamm','Birkenporling','Fliegenpilz','Steinpilz',
      'Pfifferling','Schopftintling','Gemeiner Hallimasch','Schmetterlingstramete','Zitterling',
    ],
    'Harze und Räucherstoffe': [
      'Weihrauch','Myrrhe','Fichtenharz','Kiefernharz','Lärchenharz',
      'Benzoe','Dammar','Copal','Labdanum','Mastix',
    ],
    'Räucherwerk & Räuchern': [
      'Palo Santo (Bursera graveolens)','Weißer Salbei (Salvia apiana)',
      'Wacholderholz zum Räuchern','Dammarharz','Benzoe (Styrax-Harz)',
    ],
    'Mineralien und Gesteine': [
      'Amethyst','Bergkristall','Rosenquarz','Rauchquarz','Citrin',
      'Schwarzer Turmalin','Aventurin','Achat','Jaspis','Karneol',
      'Mondstein','Labradorit','Fluorit','Lapislazuli','Sodalith',
      'Obsidian','Hämatit','Pyrit','Calcit','Howlith',
      'Malachit','Selenit','Amazonit','Tigerauge','Granat',
      'Jade','Türkis','Unakit','Rhodonit','Schungit',
    ],
    'Wachs, Salz, Erde und Naturmaterialien': [
      'Bienenwachs','Sojawachs','Rapswachs','Meersalz','Steinsalz',
      'Tonerde','Heilerde','Kaolin','Lehm','Quarzsand',
      'Holzkohle','Birkenkohle','Kork','Baumwolle','Leinen',
      'Jute','Schafwolle','Seide','Eierschale','Muschelkalk',
    ],
    'Insekten und Spinnentiere': [
      'Honigbiene','Hummel','Marienkäfer','Schmetterling','Nachtfalter',
      'Libelle','Florfliege','Ameise','Ohrwurm','Glühwürmchen',
      'Mistkäfer','Rosenkäfer','Hirschkäfer','Weberknecht','Kreuzspinne',
    ],
    'Federn, Knochen und tierische Naturfunde': [
      'Mauserfeder','Schwungfeder','Steuerfeder','Daunenfeder','Eierschale',
      'Geweihabwurf','Knochenfund','Wirbelknochen','Schneckengehäuse','Muschelschale',
    ],
  };

  static Future<int> seed(Database db) async {
    final now = DateTime.now().toIso8601String();
    var inserted = 0;
    await db.transaction((txn) async {
      final existing = await txn.query(
        'entries', columns: ['title'],
        where: 'kind = ?', whereArgs: ['Material'],
      );
      final known = existing
          .map((row) => (row['title'] as String? ?? '').toLowerCase())
          .toSet();
      for (final group in _groups.entries) {
        for (final title in group.value) {
          if (!known.add(title.toLowerCase())) continue;
          await txn.insert('entries', <String, Object?>{
            'kind': 'Material',
            'title': title,
            'category': group.key,
            'body': 'Offline-Grunddatensatz im Compendium-Naturarchiv. '
                'Dieser Eintrag ist als Material- und Bestimmungsnotiz angelegt. '
                'Eine sichere Artbestimmung ist anhand des Namens allein nicht möglich. '
                'Bitte Fundort, Merkmale und eigene Beobachtungen ergänzen.',
            'notes': 'Vorinstallierter Katalogeintrag. Persönliche Beobachtungen '
                'und Ergänzungen bleiben erhalten. Bei Wildfunden vor Verwendung '
                'Art, Herkunft und mögliche Verwechslungen fachkundig prüfen.',
            'tags': 'Grundkatalog, offline, ${group.key}',
            'inventory': 'Unbekannt',
            'status': 'Gesammelt',
            'favorite': 0,
            'transferred': 0,
            'reorder_needed': 0,
            'created': now,
            'updated': now,
          });
          inserted++;
        }
      }
      for (final profile in MaterialProfiles.allEntries.entries) {
        final rows = await txn.query(
          'entries',
          columns: ['id', ...profile.value.keys],
          where: "kind = ? AND title = ? COLLATE NOCASE AND tags LIKE ?",
          whereArgs: ['Material', profile.key, '%Grundkatalog%'],
          limit: 1,
        );
        if (rows.isEmpty) continue;
        // Only fill empty catalog fields. Never overwrite the user's own edits.
        final updates = <String, Object?>{};
        for (final field in profile.value.entries) {
          final current = rows.first[field.key];
          if (current == null || current.toString().trim().isEmpty) {
            updates[field.key] = field.value;
          }
        }
        if (updates.isNotEmpty) {
          updates['updated'] = now;
          await txn.update('entries', updates,
            where: 'id = ?', whereArgs: [rows.first['id']]);
        }
      }
    });
    return inserted;
  }
}

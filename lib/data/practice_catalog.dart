import 'package:sqflite/sqflite.dart';

/// Additive reference entries for folklore and contemporary practice.
/// Historical evidence, regional tradition and modern practice stay distinct.
class PracticeCatalog {
  static const List<Map<String, String>> _entries = [
    {
      'title': 'Spell Jars und Zaubergläser',
      'category': 'Moderne Praxis · Gefäßzauber',
      'body': 'Ein Spell Jar ist in vielen heutigen Witchcraft-Communities ein kleines Gefäß, das mit ausgewählten Symbolmaterialien, Schriftstücken oder Pflanzen gefüllt und einer persönlichen Absicht gewidmet wird. Die heute verbreitete Form ist als moderne bzw. zeitgenössische Praxis zu behandeln; eine pauschale Behauptung, sie sei ein unverändert überlieferter uralter Brauch, ist nicht belegt. Aufbau, Zutaten und Deutung unterscheiden sich stark.',
      'tradition': 'Moderne Praxis: häufig werden Zweck, Materialsymbolik, persönliche Notiz, Verschluss und Aufbewahrungsort miteinander verbunden. Historische Hauszauber, Amulette und Flaschenzauber sind verwandte, aber nicht automatisch identische Praktiken.',
      'materials': 'Sichere trockene Pflanzen, Papier, Faden, harmlose Symbolobjekte und ein sauberes Glas. Keine Körperflüssigkeiten, scharfen Gegenstände, unbekannten Pulver, Pestizidreste, verderblichen Lebensmittel oder giftigen Pflanzen verwenden.',
      'method': 'Eine sichere symbolische Gestaltung beginnt mit einem klaren, nicht schädigenden Anliegen. Materialien einzeln prüfen, trocken und sauber halten, das Glas beschriften und dicht verschließen. Nicht zum Verzehr, zur Hautanwendung oder zum Erhitzen öffnen. Für Schutz und Grenzen sind rote/schwarze Tinte, Papier, Faden oder ein Foto sichere Symbolalternativen.',
      'safety': 'Glasbruch, Schimmel durch Feuchtigkeit, Allergene, giftige Pflanzen und kleine verschluckbare Teile vermeiden. Keine Kerze auf oder direkt am Glas befestigen; keine Flüssigkeiten oder frischen Pflanzen einfüllen. Außer Reichweite von Kindern und Haustieren lagern.',
      'notes': 'Symbolische bzw. spirituelle Praxis; keine nachgewiesene übernatürliche Wirkung. Zutatenbedeutungen sind individuell und traditionsabhängig.',
      'tags': 'Spell Jar, Zauberglas, Hexenglas, moderne Praxis, Symbolik, Schutz, Absicht',
      'sources': 'Deutsche Digitale Bibliothek (historische Vergleichsquellen): https://www.deutsche-digitale-bibliothek.de/\nInternet Archive (historische Drucke): https://archive.org/\nModerne Praxis ist gesondert als zeitgenössisch zu dokumentieren.',
    },
    {
      'title': 'Bannzauber und Abwehrbräuche',
      'category': 'Volksglaube · Bann und Abwehr',
      'body': 'Bann- und Abwehrhandlungen sollen in Volksglauben und Ritualpraxis Gefahren, Unheil, unerwünschte Einflüsse oder bestimmte Ereignisse symbolisch fernhalten. Historisch begegnen Schutzformeln, Segenssprüche, Zeichen, Knoten, Schwellenbräuche und Amulette in regional sehr unterschiedlichen Formen. Einzelne Handlungen dürfen nicht ohne Quelle als allgemein verbreiteter Brauch dargestellt werden.',
      'tradition': 'Historische Belege sind regional, zeitlich und konfessionell gebunden. Moderne Witchcraft nutzt teils ähnliche Symbole neu oder kombiniert sie kreativ. Diese heutige Praxis ist von archivalisch belegter Überlieferung zu trennen.',
      'materials': 'Dokumentierte Schutzzeichen, Papier, Faden, Eisen als Symbol, Salz oder lokal belegte Pflanzen. Die konkrete Bedeutung muss jeweils für Ort und Zeitraum nachgewiesen werden.',
      'method': 'Für die Recherche zuerst Region, Zeitraum, Wortlaut und Überlieferungsträger festhalten. Historische Quellen wörtlich bzw. mit Fundstelle dokumentieren; spätere Deutungen und heutige persönliche Varianten getrennt notieren.',
      'safety': 'Keine schädigenden Stoffe, Feuerhandlungen, Grabobjekte oder gefährlichen Metalle verwenden. Schutzhandlungen dürfen keine medizinische, rechtliche oder praktische Hilfe ersetzen.',
      'notes': 'Die Wirksamkeit eines Bannzaubers ist nicht wissenschaftlich belegt. Der Eintrag dokumentiert Kulturgeschichte und Symbolpraxis.',
      'tags': 'Bannzauber, Abwehr, Schutzbrauch, Volksglaube, Schwellenbrauch, historische Quellen',
      'sources': 'Deutsche Digitale Bibliothek: https://www.deutsche-digitale-bibliothek.de/\nWikisource (historische Texte): https://de.wikisource.org/\nOpenEdition (geistes- und sozialwissenschaftliche Forschung): https://www.openedition.org/',
    },
    {
      'title': 'Flüche und Verwünschungen in der Überlieferung',
      'category': 'Volksglaube · Fluch und Verwünschung',
      'body': 'Flüche und Verwünschungen sind sprachliche oder rituelle Ausdrucksformen, denen in unterschiedlichen Kulturen die Absicht zugeschrieben wurde, Unglück, Krankheit, Verlust oder soziale Sanktion herbeizuführen. Historische Quellen können Gerichtsakten, Segens- und Fluchformeln, Inschriften, Sagen, Briefe oder volkskundliche Sammlungen sein. Eine überlieferte Behauptung ist kein Beleg für tatsächliche übernatürliche Wirkung.',
      'tradition': 'Wortlaut, Ziel, religiöser Kontext und soziale Funktion variieren stark. Historische Schadenszauber-Erzählungen, apotropäische Gegenhandlungen und moderne Internet-Flüche sind unterschiedliche Quellengattungen.',
      'materials': 'Für eine sichere kulturgeschichtliche Dokumentation genügen Transkription, Papier, Tinte und Quellenangabe. Keine biologischen Stoffe oder gefährlichen Substanzen erforderlich.',
      'method': 'Quellenwortlaut, Übersetzung, Datum, Region, Urheber/Überlieferer und Kontext erfassen. Zwischen dokumentiertem Text, späterer Nacherzählung und moderner Neuschöpfung unterscheiden.',
      'safety': 'Keine Anleitung zu realer Einschüchterung, Belästigung, Vergiftung, Selbstverletzung oder Sachbeschädigung. Wenn Fluchtexte als persönliche Schreibübung genutzt werden, auf symbolische, nicht gegen reale Personen gerichtete Formen beschränken.',
      'notes': 'Historische und folkloristische Dokumentation; keine nachgewiesene übernatürliche Wirkung. Moderne Online-Texte nicht als historische Überlieferung ausgeben.',
      'tags': 'Fluch, Verwünschung, Schadenszauber, Sagen, Spruch, Volkskunde, Geschichte',
      'sources': 'Deutsche Digitale Bibliothek: https://www.deutsche-digitale-bibliothek.de/\nWikisource: https://de.wikisource.org/\nInternet Archive: https://archive.org/',
    },
    {
      'title': 'Schutzzauber, Amulette und Schutzzeichen',
      'category': 'Volksglaube · Schutz',
      'body': 'Schutzzauber umfassen in historischen und modernen Kontexten Worte, Gebete, Zeichen, Amulette, Knoten, Hausmarken und symbolische Gegenstände, die Schutz vor Unheil ausdrücken sollten. Die konkrete Bedeutung hängt von Region, Religion, Epoche und sozialem Kontext ab.',
      'tradition': 'Historische Amulette und apotropäische Zeichen sind archäologisch und volkskundlich dokumentierbar. Moderne Hexenpraxis kann Schutzsymbole neu kombinieren; diese Varianten müssen als zeitgenössisch gekennzeichnet werden.',
      'materials': 'Papier, Faden, Stoff, Holz, sichere Pflanzen und dokumentierte Zeichen. Eisen- oder Tiermaterialien nur bei legaler Herkunft und sicherer Handhabung als Anschauungsobjekt.',
      'method': 'Eine Schutznotiz kann das verwendete Zeichen, seine belegte Herkunft, die persönliche Bedeutung und den Aufbewahrungsort dokumentieren. Persönliche Schutzhandlungen dürfen keine konkrete Gefahrenabwehr ersetzen.',
      'safety': 'Keine scharfen Gegenstände lose tragen, keine giftigen Pflanzen oder unbekannten Pulver verwenden und keine offenen Flammen unbeaufsichtigt lassen. Bei realer Bedrohung praktische Hilfe und Behörden nutzen.',
      'notes': 'Schutzbedeutungen sind kulturelle und persönliche Zuschreibungen; keine objektive Schutzwirkung behaupten.',
      'tags': 'Schutzzauber, Amulett, apotropäisch, Schutzzeichen, Hausbrauch, Volksglaube',
      'sources': 'Deutsche Digitale Bibliothek: https://www.deutsche-digitale-bibliothek.de/\nÖsterreichisches Volkskundemuseum: https://www.volkskundemuseum.at/\nOpenEdition: https://www.openedition.org/',
    },
    {
      'title': 'Volksglaube, Hausbrauch und regionale Überlieferung',
      'category': 'Volkskunde · Regionale Bräuche',
      'body': 'Volksglaube umfasst Erzählungen, Vorstellungen, Schutz- und Heilbräuche, Tabus, Kalenderbräuche und Alltagspraktiken. Er ist nicht einheitlich: lokale Varianten, soziale Gruppen, historische Veränderungen und persönliche Erzählungen prägen die Überlieferung.',
      'tradition': 'Bei jeder Aussage Region, Zeitraum, soziale Gruppe, Quelle und Überlieferungsweg festhalten. Eine einzelne Internetseite oder moderne Praxisbeschreibung belegt keinen allgemeinen deutschen oder europäischen Brauch.',
      'materials': 'Primärquellen, Ortschroniken, Museumsbestände, historische Drucke, Feldforschungsberichte und wissenschaftliche Volkskunde.',
      'method': 'Quellen nach Primärzeugnis, wissenschaftlicher Auswertung, populärer Nacherzählung und persönlichem Erfahrungsbericht unterscheiden. Zitate mit Seiten-/Archivsignatur sichern und moderne Rekonstruktionen separat markieren.',
      'safety': 'Historische Praktiken nicht ungeprüft nachahmen. Alte Rezepte können giftige, reizende oder heute verbotene Stoffe enthalten.',
      'notes': 'Der Eintrag ist ein Rechercheleitfaden, keine Behauptung einer einheitlichen Tradition.',
      'tags': 'Volksglaube, Volkskunde, Hausbrauch, Regionalgeschichte, Überlieferung, Brauchtum',
      'sources': 'Deutsche Digitale Bibliothek: https://www.deutsche-digitale-bibliothek.de/\nÖsterreichisches Volkskundemuseum: https://www.volkskundemuseum.at/\nOpenEdition: https://www.openedition.org/',
    },
    {
      'title': 'Historische Zaubertexte und moderne Witchcraft unterscheiden',
      'category': 'Quellenkunde · Historisch und modern',
      'body': 'Ein historischer Zaubertext ist nur dann historisch belegt, wenn eine datierbare Quelle mit nachvollziehbarer Provenienz vorliegt. Moderne Bücher, Blogs, Foren und Social-Media-Beiträge können wertvolle Quellen zur Gegenwartspraxis sein, belegen aber nicht automatisch ältere Ursprünge.',
      'tradition': 'Vier Ebenen getrennt führen: Primärquelle/zeitgenössisches Zeugnis, wissenschaftliche Forschung, spätere populäre Darstellung und heutige persönliche Praxis. Überlieferungslücken offen benennen.',
      'materials': 'Bibliografische Angaben, Archivsignatur, Ausgabe, Seitenzahl, Originalsprache, Übersetzung und Abrufdatum.',
      'method': 'Jede Behauptung mit genauer Fundstelle verknüpfen. Suchtreffer zunächst als ungeprüft markieren. Moderne Varianten mit Veröffentlichungsdatum und Urheber dokumentieren.',
      'safety': 'Keine historischen Handlungsanleitungen zu Gift, Selbstverletzung, gefährlichen Feuerhandlungen oder illegaler Beschaffung reproduzieren.',
      'notes': 'Quellenkritik ist Voraussetzung für belastbare Aussagen über Flüche, Bannzauber, Spell Jars und Volksglauben.',
      'tags': 'Quellenkritik, Primärquelle, historische Praxis, moderne Witchcraft, Überlieferung',
      'sources': 'Deutsche Digitale Bibliothek: https://www.deutsche-digitale-bibliothek.de/\nWikisource: https://de.wikisource.org/\nInternet Archive: https://archive.org/\nOpenEdition: https://www.openedition.org/',
    },
  ];

  static Future<int> seed(Database db) async {
    final now = DateTime.now().toIso8601String();
    var inserted = 0;
    await db.transaction((txn) async {
      for (final entry in _entries) {
        final existing = await txn.query('entries',
          columns: ['id'],
          where: 'kind = ? AND title = ? COLLATE NOCASE',
          whereArgs: ['Wissen', entry['title']],
          limit: 1,
        );
        final int id;
        if (existing.isNotEmpty) {
          id = existing.first['id'] as int;
        } else {
          id = await txn.insert('entries', {
            ...entry,
            'kind': 'Wissen',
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
        final urls = (entry['sources'] ?? '')
            .split('\\n')
            .where((line) => line.contains('https://'))
            .map((line) => line.substring(line.indexOf('https://')).trim())
            .toSet();
        for (final url in urls) {
          final sourceRows = await txn.query('sources',
            columns: ['id'], where: 'url = ?', whereArgs: [url], limit: 1);
          final int sourceId;
          if (sourceRows.isNotEmpty) {
            sourceId = sourceRows.first['id'] as int;
          } else {
            final title = entry['title']!;
            sourceId = await txn.insert('sources', {
              'title': title,
              'source_type': 'Quellenportal / Rechercheeinstieg',
              'url': url,
              'tradition': entry['category'],
              'notes': 'Rechercheeinstieg. Einzelne Behauptungen müssen in einer konkreten Publikation oder Archivquelle belegt werden.',
              'created': now,
              'updated': now,
            });
          }
          await txn.insert('source_links', {
            'source_id': sourceId,
            'target_type': 'entry',
            'target_id': id,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
    });
    return inserted;
  }
}

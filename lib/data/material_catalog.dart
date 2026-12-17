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
      'Ceylon-Zimt','Gewürznelke','Schwarzer Pfeffer','Bunter Pfeffer','Piment','Koriander','Kreuzkümmel',
      'Fenchel','Anis','Kardamom','Kurkuma','Ingwer',
      'Muskatnuss','Sternanis','Vanille','Safran','Paprika',
      'Oregano','Majoran','Basilikum','Dill','Petersilie',
      'Schnittlauch','Lorbeer','Kümmel','Bockshornklee','Senf','Zwiebel','Knoblauch','Chili',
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
    'Wasserarten': [
      'Mondwasser','Sonnenwasser','Regenwasser','Sturmwasser','Gewitterwasser',
      'Quellwasser','Flusswasser','Bachwasser','Meerwasser','Ozeanwasser',
      'Schneewasser','Tauwasser','Nebelwasser','Morgenwasser','Neumondwasser',
      'Vollmondwasser','Finsterniswasser','Morgenregenwasser','Brunnenwasser',
    ],
    'Öle und Ölauszüge': [
      'Olivenöl als Trägeröl','Mandelöl als Trägeröl','Jojobaöl als Trägeröl',
      'Sonnenblumenöl als Trägeröl','Rapsöl als Trägeröl','Kokosöl als Trägeröl',
      'Kräuteröl-Mazerat','Lavendelöl-Mazerat','Ringelblumenöl-Mazerat',
      'Rosmarinöl-Mazerat','Johanniskrautöl-Mazerat','Knoblauchöl-Mazerat',
      'Rosenöl-Mazerat','Zitronenschalenöl-Mazerat','Duftöl-Mischung',
    ],
    'Nägel, Metall und Fundstücke': [
      'Rostiger Eisennagel','Alter Eisennagel','Sargnagel (historischer Fund)',
      'Schmiedeeiserner Nagel','Eisenspäne','Schlüssel aus Eisen',
    ],
    'Körperbezogene und sensible Materialien': [
      'Eigenes Blut (symbolischer Brauch)','Haar','Nagelabschnitt',
      'Speichel','Getrocknete Insekten (unbehandelt)','Insekt nach Insektenspray-Kontakt',
      'Totes Insekt (Fundstück, Herkunft unbekannt)',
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
      'Stubenfliege','Schmeißfliege','Fruchtfliege','Trauermücke','Schwebfliege',
      'Stechmücke','Wespe','Deutsche Wespe','Gemeine Wespe','Hornisse',
      'Wildbiene','Hummelkönigin','Tagpfauenauge','Kleiner Fuchs','Admiral',
      'Kohlweißling','Zitronenfalter','Maikäfer','Marienkäfer (Siebenpunkt)','Ohrwurm',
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
      // Remove only the exact legacy machine-generated starter text from
      // catalog rows. User-authored edits and custom entries remain untouched.
      await txn.rawUpdate(
        "UPDATE entries SET body = '', "
        "notes = CASE WHEN notes = ? THEN '' ELSE notes END, updated = ? "
        "WHERE kind = ? AND tags LIKE ? AND body LIKE ?",
        [
          'Vorinstallierter Katalogeintrag. Persönliche Beobachtungen '
              'und Ergänzungen bleiben erhalten. Bei Wildfunden vor Verwendung '
              'Art, Herkunft und mögliche Verwechslungen fachkundig prüfen.',
          now,
          'Material',
          '%Grundkatalog%',
          'Offline-Grunddatensatz im Compendium-Naturarchiv.%',
        ],
      );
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
            'body': '',
            'notes': '',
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
          columns: ['id', 'body', 'notes', 'category', 'tags', ...profile.value.keys],
          where: "kind = ? AND title = ? COLLATE NOCASE AND tags LIKE ?",
          whereArgs: ['Material', profile.key, '%Grundkatalog%'],
          limit: 1,
        );
        if (rows.isEmpty) continue;
        final row = rows.first;
        final group = (row['category'] as String?) ?? '';
        final updates = <String, Object?>{};

        // Catalog rows are marked explicitly. Replace only exact machine-seeded
        // placeholder text or unchanged category boilerplate; never overwrite
        // a user's edited text, notes, or a separately created entry.
        final body = (row['body'] as String?) ?? '';
        final generatedBody = body.startsWith(
          'Offline-Grunddatensatz im Compendium-Naturarchiv.',
        );
        final curatedBody = profile.value['body'];
        if ((body.trim().isEmpty || generatedBody) &&
            curatedBody != null && curatedBody.trim().isNotEmpty) {
          updates['body'] = curatedBody;
        }

        for (final field in profile.value.entries) {
          final current = row[field.key];
          final isEmpty = current == null || current.toString().trim().isEmpty;
          if (isEmpty) {
            updates[field.key] = field.value;
          }
        }
        if (updates.isNotEmpty) {
          updates['updated'] = now;
          await txn.update('entries', updates,
            where: 'id = ?', whereArgs: [row['id']]);
        }
      }

      // Import individual source references into the source archive and link
      // them idempotently to their material entry.
      final sourceRows = await txn.query(
        'entries',
        columns: ['id', 'title', 'category', 'sources', 'tags'],
        where: "kind = ? AND tags LIKE ? AND sources IS NOT NULL AND TRIM(sources) != ''",
        whereArgs: ['Material', '%Grundkatalog%'],
      );
      final sourcePattern = RegExp(r'([^:;\\n]+):\\s*(https?://[^\\s;]+)');
      for (final entry in sourceRows) {
        final rawSources = entry['sources'] as String? ?? '';
        for (final match in sourcePattern.allMatches(rawSources)) {
          final sourceTitle = match.group(1)!.trim();
          final url = match.group(2)!.trim().replaceAll(RegExp(r'[.,)]+$'), '');
          if (sourceTitle.isEmpty || url.isEmpty) continue;
          final existingSources = await txn.query(
            'sources', columns: ['id'], where: 'url = ?', whereArgs: [url], limit: 1,
          );
          final sourceId = existingSources.isNotEmpty
              ? existingSources.first['id'] as int
              : await txn.insert('sources', {
                  'title': sourceTitle,
                  'source_type': 'Individuelle Fachquelle',
                  'url': url,
                  'tradition': entry['category'] as String? ?? '',
                  'notes': 'Aus Materialprofil „${entry['title']}“ übernommen.',
                  'created': now,
                  'updated': now,
                });
          await txn.insert('source_links', {
            'source_id': sourceId,
            'target_type': 'entry',
            'target_id': entry['id'] as int,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // Seed a small Simmerpot collection without touching existing user recipes.
      final simmerpots = <Map<String, String>>[
        {
          'title':'Winterwald – Orange, Tanne & Zimt',
          'purpose':'Warmer, waldig-würziger Raumduft für die Winterzeit; symbolisch mit Geborgenheit und Ruhe verbunden.',
          'ingredients':'1 Liter Wasser; 3 Orangenscheiben; 1 kleine Zimtstange; 1 Zweig unbehandelte Tanne oder Fichte; 2 Nelken.',
          'method':'Alles in einen offenen Topf geben und langsam erhitzen. Nur sanft simmern lassen, nicht sprudelnd kochen. Wasserstand regelmäßig prüfen und bei Bedarf heißes Wasser nachfüllen. Niemals unbeaufsichtigt lassen.',
          'preparation_time':'5 Minuten Vorbereitung',
          'steeping_time':'30–90 Minuten unter Aufsicht; Duft nach Wunsch anpassen.',
          'shelf_life':'Frisch zubereiten; Reste nach vollständigem Abkühlen entsorgen oder kurzfristig gekühlt aufbewahren und zeitnah verbrauchen.',
          'storage':'Nicht unbeaufsichtigt auf dem Herd stehen lassen. Nicht zum Verzehr bestimmt.',
          'notes':'Nur sicher bestimmte, unbehandelte Pflanzen verwenden. Keine ätherischen Öle zugeben. Von Kindern und Haustieren fernhalten.'
        },
        {
          'title':'Klarer Morgen – Zitrone, Rosmarin & Lorbeer',
          'purpose':'Frischer, krautig-zitrischer Duft für einen klaren Start; symbolisch mit Neubeginn und Fokus verbunden.',
          'ingredients':'1 Liter Wasser; 2–3 Scheiben unbehandelte Zitrone; 1 kleiner Rosmarinzweig; 1–2 Lorbeerblätter.',
          'method':'Zutaten in einen Topf mit Wasser geben, langsam erwärmen und auf kleinster Stufe sanft simmern lassen. Nicht austrocknen lassen; bei Bedarf Wasser ergänzen.',
          'preparation_time':'5 Minuten',
          'steeping_time':'20–60 Minuten unter Aufsicht',
          'shelf_life':'Am selben Tag verwenden; Reste nicht über mehrere Tage stehen lassen.',
          'storage':'Topf und Herd während des gesamten Vorgangs beaufsichtigen.',
          'notes':'Zitrusschalen können bei empfindlichen Personen reizen. Nur frische, saubere und unbehandelte Zutaten nutzen.'
        },
        {
          'title':'Frühlingsgarten – Apfel, Rose & Lavendel',
          'purpose':'Weicher blumig-fruchtiger Duft; symbolisch mit Leichtigkeit, Freundlichkeit und Aufbruch verbunden.',
          'ingredients':'1 Liter Wasser; ½ Apfel in Scheiben; 1 EL lebensmitteltaugliche getrocknete Rosenblüten; 1 TL getrocknete Lavendelblüten.',
          'method':'Apfel und Wasser langsam erhitzen. Rosen- und Lavendelblüten erst später zugeben und nur sanft ziehen bzw. simmern lassen. Bei zu intensivem Duft Wasser ergänzen.',
          'preparation_time':'5 Minuten',
          'steeping_time':'15–30 Minuten unter Aufsicht',
          'shelf_life':'Frisch zubereiten und am selben Tag entsorgen.',
          'storage':'Nicht trinken. Während des Erhitzens nie unbeaufsichtigt lassen.',
          'notes':'Nur eindeutig bestimmte, unbehandelte Blüten ohne Pestizide verwenden. Bei Duftstoffallergien weglassen.'
        },
        {
          'title':'Kräuterhaus – Thymian, Salbei & Apfel',
          'purpose':'Herb-fruchtiger Küchenduft; symbolisch mit Ordnung und Behaglichkeit verbunden.',
          'ingredients':'1 Liter Wasser; 2 Apfelscheiben; 1 kleiner Zweig Thymian; 1 kleines Salbeiblatt.',
          'method':'Alles in Wasser geben, langsam erwärmen und nur leicht simmern lassen. Mit sehr kleinen Kräutermengen beginnen, da Salbei und Thymian intensiv duften.',
          'preparation_time':'5 Minuten',
          'steeping_time':'15–25 Minuten unter Aufsicht',
          'shelf_life':'Frisch zubereiten; Reste nach dem Abkühlen entsorgen.',
          'storage':'Topf nicht trockenkochen lassen. Von Kindern und Haustieren fernhalten.',
          'notes':'Raumduft, kein Tee und keine Inhalationsmischung. Bei Asthma oder Duftempfindlichkeit nicht verwenden.'
        }
      ];
      final knownRecipes=(await txn.query('recipes',columns:['title']))
        .map((row)=>(row['title'] as String? ?? '').toLowerCase()).toSet();
      for(final recipe in simmerpots){
        if(!knownRecipes.add(recipe['title']!.toLowerCase()))continue;
        await txn.insert('recipes',{
          'title':recipe['title'],
          'recipe_type':'Simmerpot',
          'purpose':recipe['purpose'],
          'ingredients':recipe['ingredients'],
          'method':recipe['method'],
          'preparation_time':recipe['preparation_time'],
          'steeping_time':recipe['steeping_time'],
          'shelf_life':recipe['shelf_life'],
          'storage':recipe['storage'],
          'notes':recipe['notes'],
          'sources':'Compendium-Grundrezept; Duft- und Symbolzuordnungen sind subjektiv.',
          'ingredient_entry_ids':'[]',
          'created':now,
          'updated':now,
        });
        inserted++;
      }
    });
    return inserted;
  }
}
), '');
          if (sourceTitle.isEmpty || url.isEmpty) continue;
          final existingSources = await txn.query(
            'sources', columns: ['id'], where: 'url = ?', whereArgs: [url], limit: 1,
          );
          int sourceId;
          if (existingSources.isNotEmpty) {
            sourceId = existingSources.first['id'] as int;
          } else {
            sourceId = await txn.insert('sources', {
              'title': sourceTitle,
              'source_type': 'Individuelle Fachquelle',
              'url': url,
              'tradition': entry['category'] as String? ?? '',
              'notes': 'Aus dem kuratierten Materialprofil „${entry['title']}“ übernommen. Die Quelle ist diesem Eintrag zugeordnet; konkrete Aussagen müssen im Original geprüft werden.',
              'created': now,
              'updated': now,
            });
          }
          await txn.insert('source_links', {
            'source_id': sourceId,
            'target_type': 'entry',
            'target_id': entry['id'] as int,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // No category-wide boilerplate is copied into material records.
      // Only explicitly curated MaterialProfiles fields are applied above.
      // Seed a small Simmerpot collection without touching existing user recipes.
      final simmerpots = <Map<String, String>>[
        {
          'title':'Winterwald – Orange, Tanne & Zimt',
          'purpose':'Warmer, waldig-würziger Raumduft für die Winterzeit; symbolisch mit Geborgenheit und Ruhe verbunden.',
          'ingredients':'1 Liter Wasser; 3 Orangenscheiben; 1 kleine Zimtstange; 1 Zweig unbehandelte Tanne oder Fichte; 2 Nelken.',
          'method':'Alles in einen offenen Topf geben und langsam erhitzen. Nur sanft simmern lassen, nicht sprudelnd kochen. Wasserstand regelmäßig prüfen und bei Bedarf heißes Wasser nachfüllen. Niemals unbeaufsichtigt lassen.',
          'preparation_time':'5 Minuten Vorbereitung',
          'steeping_time':'30–90 Minuten unter Aufsicht; Duft nach Wunsch anpassen.',
          'shelf_life':'Frisch zubereiten; Reste nach vollständigem Abkühlen entsorgen oder kurzfristig gekühlt aufbewahren und zeitnah verbrauchen.',
          'storage':'Nicht unbeaufsichtigt auf dem Herd stehen lassen. Nicht zum Verzehr bestimmt.',
          'notes':'Nur sicher bestimmte, unbehandelte Pflanzen verwenden. Keine ätherischen Öle zugeben. Von Kindern und Haustieren fernhalten.'
        },
        {
          'title':'Klarer Morgen – Zitrone, Rosmarin & Lorbeer',
          'purpose':'Frischer, krautig-zitrischer Duft für einen klaren Start; symbolisch mit Neubeginn und Fokus verbunden.',
          'ingredients':'1 Liter Wasser; 2–3 Scheiben unbehandelte Zitrone; 1 kleiner Rosmarinzweig; 1–2 Lorbeerblätter.',
          'method':'Zutaten in einen Topf mit Wasser geben, langsam erwärmen und auf kleinster Stufe sanft simmern lassen. Nicht austrocknen lassen; bei Bedarf Wasser ergänzen.',
          'preparation_time':'5 Minuten',
          'steeping_time':'20–60 Minuten unter Aufsicht',
          'shelf_life':'Am selben Tag verwenden; Reste nicht über mehrere Tage stehen lassen.',
          'storage':'Topf und Herd während des gesamten Vorgangs beaufsichtigen.',
          'notes':'Zitrusschalen können bei empfindlichen Personen reizen. Nur frische, saubere und unbehandelte Zutaten nutzen.'
        },
        {
          'title':'Frühlingsgarten – Apfel, Rose & Lavendel',
          'purpose':'Weicher blumig-fruchtiger Duft; symbolisch mit Leichtigkeit, Freundlichkeit und Aufbruch verbunden.',
          'ingredients':'1 Liter Wasser; ½ Apfel in Scheiben; 1 EL lebensmitteltaugliche getrocknete Rosenblüten; 1 TL getrocknete Lavendelblüten.',
          'method':'Apfel und Wasser langsam erhitzen. Rosen- und Lavendelblüten erst später zugeben und nur sanft ziehen bzw. simmern lassen. Bei zu intensivem Duft Wasser ergänzen.',
          'preparation_time':'5 Minuten',
          'steeping_time':'15–30 Minuten unter Aufsicht',
          'shelf_life':'Frisch zubereiten und am selben Tag entsorgen.',
          'storage':'Nicht trinken. Während des Erhitzens nie unbeaufsichtigt lassen.',
          'notes':'Nur eindeutig bestimmte, unbehandelte Blüten ohne Pestizide verwenden. Bei Duftstoffallergien weglassen.'
        },
        {
          'title':'Kräuterhaus – Thymian, Salbei & Apfel',
          'purpose':'Herb-fruchtiger Küchenduft; symbolisch mit Ordnung und Behaglichkeit verbunden.',
          'ingredients':'1 Liter Wasser; 2 Apfelscheiben; 1 kleiner Zweig Thymian; 1 kleines Salbeiblatt.',
          'method':'Alles in Wasser geben, langsam erwärmen und nur leicht simmern lassen. Mit sehr kleinen Kräutermengen beginnen, da Salbei und Thymian intensiv duften.',
          'preparation_time':'5 Minuten',
          'steeping_time':'15–25 Minuten unter Aufsicht',
          'shelf_life':'Frisch zubereiten; Reste nach dem Abkühlen entsorgen.',
          'storage':'Topf nicht trockenkochen lassen. Von Kindern und Haustieren fernhalten.',
          'notes':'Raumduft, kein Tee und keine Inhalationsmischung. Bei Asthma oder Duftempfindlichkeit nicht verwenden.'
        }
      ];
      final knownRecipes=(await txn.query('recipes',columns:['title']))
        .map((row)=>(row['title'] as String? ?? '').toLowerCase()).toSet();
      for(final recipe in simmerpots){
        if(!knownRecipes.add(recipe['title']!.toLowerCase()))continue;
        await txn.insert('recipes',{
          'title':recipe['title'],
          'recipe_type':'Simmerpot',
          'purpose':recipe['purpose'],
          'ingredients':recipe['ingredients'],
          'method':recipe['method'],
          'preparation_time':recipe['preparation_time'],
          'steeping_time':recipe['steeping_time'],
          'shelf_life':recipe['shelf_life'],
          'storage':recipe['storage'],
          'notes':recipe['notes'],
          'sources':'Compendium-Grundrezept; Duft- und Symbolzuordnungen sind subjektiv.',
          'ingredient_entry_ids':'[]',
          'created':now,
          'updated':now,
        });
        inserted++;
      }
    });
    return inserted;
  }
}

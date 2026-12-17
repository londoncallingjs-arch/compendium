import 'package:sqflite/sqflite.dart';

/// Additive seed: creates only missing starter recipes and never edits user rows.
class MagicalOilRecipeSeed {
  static const List<Map<String,String>> _recipes = [
    {
      'title':'Liebes- & Anziehungsöl',
      'purpose':'Symbolisches Öl für Selbstwert, Zuneigung, Offenheit und liebevolle Begegnungen. Es beeinflusst weder den Willen noch die Gefühle anderer Menschen.',
      'ingredients':'100 ml Jojobaöl oder fraktioniertes Kokosöl; 1 TL vollständig getrocknete Rosenblüten; 1 kleine getrocknete Vanilleschote; 1 Kardamomkapsel, leicht geöffnet; optional Rosenquarz als äußerlich beigelegter Symbolstein (nicht ins Öl geben). Ätherische Öle sind für diese Rezeptur nicht erforderlich.',
      'method':'1. Ein sauberes, vollständig trockenes Schraubglas sterilisieren und restlos trocknen. 2. Nur vollständig trockene Pflanzenbestandteile einfüllen; mit Trägeröl vollständig bedecken. 3. 2–3 Wochen dunkel bei Raumtemperatur ziehen lassen, täglich sanft schwenken. 4. Durch einen sauberen Papier- oder Stofffilter abseihen und in eine dunkle, trockene Flasche füllen. 5. Etikett mit Zutaten und Herstellungsdatum ergänzen. Für eine Duftvariante ausschließlich hautgeeignete, IFRA-konforme Duftstoffe nach Herstellerangabe verwenden; keine pauschale Tropfenzahl übernehmen.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2–3 Wochen',
      'shelf_life':'Bei trockenen Zutaten, sauberer Herstellung und unverändertem Geruch höchstens 3 Monate; bei Trübung, Gasbildung, Schimmel oder ranzigem Geruch entsorgen.',
      'storage':'Dunkel, kühl und gut verschlossen lagern. Wasser und feuchte Finger fernhalten.',
      'notes':'Zuordnung in moderner westlicher Esoterik: Venus · zunehmender Mond oder Vollmond · Element Wasser. Rose wird häufig Liebe und Selbstachtung zugeordnet; Vanille Wärme, Kardamom Anziehung; Rosenquarz ist ein moderner Symbolbezug, keine nachgewiesene Wirkung. Verwendung: wenige Tropfen auf ein Amulett oder einen Duftstein; Kerzen nur äußerlich und sparsam am kalten Wachs salben, Docht und Flamme frei halten. Nicht ins Badewasser geben und nicht auf Schleimhäute. Quellen: Cunningham, The Complete Book of Incense, Oils & Brews (Llewellyn, 1989); Tisserand & Young, Essential Oil Safety, 2. Aufl. (2014), https://www.eoilsafety.com/ . Sicherheit: nur trockene Botanicals verwenden; niemals frische Rosen oder feuchte Pflanzen in Öl einlegen (Botulismus-/Mikrobenrisiko). Erst an kleiner Hautstelle testen; bei Allergie nicht anwenden. Nicht einnehmen.',
    },
    {
      'title':'Geld-, Wohlstands- & Erfolgsöl',
      'purpose':'Rituelles Symbol für planvolles Handeln, berufliche Chancen, Großzügigkeit und finanzielle Klarheit – kein Versprechen auf Geldgewinn.',
      'ingredients':'100 ml Olivenöl oder Jojobaöl; 1 TL vollständig getrocknete Patchouliblätter; 1 kleine Zimtstange (Ceylon); 1 TL getrocknetes Basilikum; 1 TL vollständig getrocknete Orangenschale. Pyrit oder grüner Aventurin nur als Symbolstein neben dem Gefäß, niemals einlegen.',
      'method':'1. Trockenes Glas und trockene Zutaten vorbereiten. 2. Botanicals einfüllen und mit Trägeröl bedecken. 3. 2 Wochen dunkel mazerieren und täglich schwenken. 4. Filtern, in dunkle Flasche füllen und beschriften. 5. Vor jeder Verwendung Geruch und Aussehen prüfen.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2 Wochen',
      'shelf_life':'Maximal 3 Monate bei sauberer, wasserfreier Herstellung; bei Veränderung sofort entsorgen.',
      'storage':'Kühl, dunkel und luftdicht; nicht neben Herd oder Heizung.',
      'notes':'Zuordnung: Jupiter (Wachstum/Weite) oder Sonne (Erfolg) · zunehmender Mond · Element Erde. Patchouli wird in moderner westlicher Magie mit Wohlstand verbunden; Zimt mit Tatkraft, Basilikum mit Glück, Orange mit Zuversicht. Verwendung: Amulett, Tagebuch-/Projektumschlag oder äußerlich auf kaltes Kerzenwachs; keine Geldscheine oder Lebensmittel damit behandeln. Keine Anwendung im Bad. Quellen: Cunningham, The Complete Book of Incense, Oils & Brews (1989); Tisserand & Young, Essential Oil Safety (2014), https://www.eoilsafety.com/ . Sicherheit: Zimtöl nicht als DIY-Hautzusatz verwenden; Zimtgewürz kann ebenfalls reizen. Zitrusschalen können phototoxische Bestandteile enthalten; dieses Mazerat nicht vor UV-Exposition auf Haut geben. Nur vollständig getrocknete Zutaten, niemals frische Kräuter (Botulismus-/Mikrobenrisiko). Nicht einnehmen.',
    },
    {
      'title':'Schutz- & Abwehröl',
      'purpose':'Symbolisches Schutzöl für persönliche Grenzen, Besonnenheit und das Gefühl von Sicherheit.',
      'ingredients':'100 ml Jojoba- oder Olivenöl; 1 TL getrockneter Rosmarin; 1 TL getrocknete Wacholderbeeren, leicht angedrückt; 3 schwarze Pfefferkörner; 1 TL getrocknete Salbeiblätter. Keine ätherischen Öle nötig.',
      'method':'1. Ein vollständig trockenes Gefäß vorbereiten. 2. Nur trockene Zutaten einfüllen und mit Öl bedecken. 3. 2 Wochen dunkel ziehen lassen, täglich sanft schwenken. 4. Sorgfältig filtern und beschriften. 5. Bei Hautempfindlichkeit ausschließlich als äußeres Symbolöl auf Gegenständen verwenden.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2 Wochen',
      'shelf_life':'Bis zu 3 Monate, sofern wasserfrei, sauber und unverändert.',
      'storage':'Dunkel, kühl, fest verschlossen und außerhalb der Reichweite von Kindern.',
      'notes':'Zuordnung: Mars oder Saturn · abnehmender Mond · Element Feuer/Erde (je nach Tradition). Rosmarin und Wacholder sind in europäischen Volksbräuchen mit Reinigung und Schutz verbunden; Salbei-Zuordnungen unterscheiden sich regional. Verwendung: Amulett, Türschild oder kaltes Kerzengefäß; nicht auf Türgriffe, Böden oder Oberflächen geben, auf denen Menschen/Haustiere ausrutschen könnten. Quellen: Hutton, The Triumph of the Moon (1999); Cunningham (1989); BfR, https://www.bfr.bund.de/ . Sicherheit: Pfeffer und Wacholder können reizen; keine ätherischen Öle unverdünnt auftragen. Nur trockene Kräuter (frische Kräuter in Öl bergen mikrobiologische Risiken einschließlich Botulismus). Nicht einnehmen, nicht in Augen oder Schleimhäute.',
    },
    {
      'title':'Bann-, Trennungs- & Umkehröl',
      'purpose':'Historisch eingeordnetes Symbolöl für Abgrenzung, das Beenden belastender Verbindungen und das Zurückweisen unerwünschter Einflüsse. Es dient nicht dazu, Personen zu schädigen.',
      'ingredients':'100 ml Jojobaöl; 1 TL getrockneter Rosmarin; 1 TL Wacholderbeeren; 1 TL getrockneter Ysop oder Salbei. Keine Chili-, Capsicum-, Kampfer- oder reizenden ätherischen Ölzusätze. Keine Bestandteile unbekannter Herkunft.',
      'method':'1. Gefäß vollständig reinigen und trocknen. 2. Trockene Kräuter einfüllen, mit Öl bedecken. 3. 2 Wochen dunkel mazerieren und täglich schwenken. 4. Filtern, beschriften und als reines Symbolöl aufbewahren. 5. Für eine Trennungsarbeit nur auf Papier, einem Amulett oder einem äußeren Ritualgegenstand verwenden.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2 Wochen',
      'shelf_life':'Maximal 3 Monate; bei jeder Auffälligkeit entsorgen.',
      'storage':'Dunkel, kühl, kindersicher und getrennt von Lebensmitteln.',
      'notes':'Historischer Kontext: „Hot Foot“ ist eine Hoodoo-/Conjure-Tradition afroamerikanischer Herkunft, die in Quellen als Wegschick- bzw. Vertreibungsarbeit beschrieben wird; konkrete Rezepturen variieren. „Fiery Wall of Protection“ ist eine moderne Handels-/Ritualbezeichnung für Schutzmischungen und keine einheitlich belegte historische Rezeptur. Diese sichere, reizstofffreie Rezeptur ist eine zeitgenössische, symbolische Abwandlung und ausdrücklich kein authentisches historisches Original. Zuordnung: Mars/Saturn · abnehmender Mond · Feuer/Erde. Verwendung: Papier, Amulett oder kaltes Kerzengefäß; nicht auf Haut, Tiere, fremdes Eigentum oder Wege auftragen. Quellen: Yvonne P. Chireau, Black Magic: Religion and the African American Conjuring Tradition (2003); Carolyn Morrow Long, Spiritual Merchants (2001); Smithsonian NMAAHC, https://nmaahc.si.edu/ . Sicherheit: Hot-Foot-Handelsprodukte können stark reizende Zutaten enthalten – nicht nachbauen oder auf Haut verwenden. Keine frischen Kräuter in Öl (Botulismus-/Mikrobenrisiko). Nicht einnehmen oder verbrennen.',
    },
    {
      'title':'Reinigungs- & Segnungsöl',
      'purpose':'Symbolisches Öl für einen bewussten Neubeginn, innere Ordnung und Segenshandlungen.',
      'ingredients':'100 ml Olivenöl oder Jojobaöl; 1 TL getrocknete Lavendelblüten; 1 TL getrocknete Weihrauchstücke (Boswellia, lebensmitteltauglich ist nicht erforderlich, aber sauber und rückstandsfrei); 1 TL getrocknete Myrrhe; optional 1 TL vollständig getrocknete Zitronenschale – bei Hautkontakt wegen möglicher Phototoxizität weglassen.',
      'method':'1. Ein sauberes, vollständig trockenes Glas verwenden. 2. Trockene Zutaten einfüllen und mit Öl bedecken. 3. 2–3 Wochen dunkel mazerieren. 4. Durch feinen Filter abseihen. 5. In dunkle Flasche geben und Zutaten/Datum notieren.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2–3 Wochen',
      'shelf_life':'Maximal 3 Monate bei wasserfreier Herstellung.',
      'storage':'Kühl und dunkel lagern; nicht mit Wasser verunreinigen.',
      'notes':'Zuordnung: Sonne oder Jupiter · zunehmender Mond/Neumond · Element Luft und Feuer. Weihrauch und Myrrhe besitzen lange dokumentierte religiöse und Handelsgeschichte; moderne magische Zuordnungen variieren. Verwendung: äußere Segnung eines Amuletts oder kalten Kerzenhalters; nicht als Badezusatz. Quellen: Board of Trustees of the Royal Botanic Gardens, Kew POWO, https://powo.science.kew.org/ ; Cunningham (1989); Tisserand & Young (2014), https://www.eoilsafety.com/ . Sicherheit: Harze können Kontaktallergien auslösen. Zitronenschale nicht auf Haut verwenden; bestimmte Zitrusöle sind phototoxisch. Nur trockene Zutaten; frische Kräuter/Schalen erhöhen Verderb- und Botulismusrisiko. Nicht einnehmen.',
    },
    {
      'title':'Mond-, Intuitions- & Traumöl',
      'purpose':'Symbolisches Öl für Traumtagebuch, Selbstreflexion und eine ruhige Abendroutine; keine Wirkung auf Träume oder Wahrnehmung zugesichert.',
      'ingredients':'100 ml Jojobaöl; 1 TL getrockneter Beifuß; 1 TL getrocknete Jasminblüten; 1 TL getrocknete Kamillenblüten. Mondstein als Symbolstein neben der Flasche, nicht einlegen.',
      'method':'1. Trockenes Glas und ausschließlich vollständig getrocknete Blüten/Kräuter bereitstellen. 2. Mit Jojobaöl bedecken. 3. 10–14 Tage dunkel ziehen lassen. 4. Filtern und beschriften. 5. Bei empfindlicher Haut nur auf einen Duftstein oder Stoffbeutel geben.',
      'preparation_time':'15 Minuten',
      'steeping_time':'10–14 Tage',
      'shelf_life':'Maximal 2–3 Monate; bei Trübung, Schimmel oder Geruchsänderung entsorgen.',
      'storage':'Kühl, dunkel und dicht verschlossen.',
      'notes':'Zuordnung: Mond · zunehmender Mond oder Vollmond · Element Wasser. Beifuß ist in europäischen Quellen mit Volksglauben und Schutzbräuchen verbunden; Jasmin- und Mondstein-Zuordnungen sind in vielen heutigen esoterischen Systemen verbreitet, aber nicht universell historisch. Verwendung: Duftstein neben das Traumtagebuch; nicht ins Kopfkissen, nicht in Augen-/Gesichtsbereich und nicht ins Bad. Quellen: Hutton (1999); Cunningham (1989); EMA/HMPC zu Matricaria, https://www.ema.europa.eu/ . Sicherheit: Beifuß kann Allergien auslösen; Korbblütler-Allergie beachten. Beifuß nicht innerlich anwenden; in Schwangerschaft vorsichtshalber meiden. Nur trockene Zutaten, keine frischen Blüten (Botulismus-/Mikrobenrisiko). Nicht einnehmen.',
    },
    {
      'title':'Mut-, Kraft- & Sonnenöl',
      'purpose':'Symbolisches Öl für Zuversicht, Entschlossenheit und einen bewussten Start in Vorhaben.',
      'ingredients':'100 ml Olivenöl oder Jojobaöl; 1 Lorbeerblatt, vollständig getrocknet und zerbrochen; 2 dünne Scheiben vollständig getrockneter Ingwer; 1 TL getrocknete Johanniskrautblüten. Bernstein als Symbolstein danebenlegen, nicht in das Öl geben.',
      'method':'1. Vollständig trockenes Glas bereitstellen. 2. Nur vollständig getrocknete Pflanzenteile einfüllen und mit Öl bedecken. 3. 2 Wochen dunkel mazerieren. 4. Filtern und beschriften. 5. Wegen Johanniskraut und möglicher phototoxischer Bestandteile ausschließlich auf Gegenständen verwenden, nicht auf Haut.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2 Wochen',
      'shelf_life':'Maximal 2 Monate; Johanniskrautmazerat bei Farb-, Geruchs- oder Konsistenzänderung entsorgen.',
      'storage':'Dunkle Flasche, kühl und lichtgeschützt.',
      'notes':'Zuordnung: Sonne · zunehmender Mond/Sonntag · Element Feuer. Lorbeer wird in antiken und späteren europäischen Quellen mit Sieg und Apollon verbunden; moderne Sonnenzuordnungen sind traditionsabhängig. Johanniskraut ist historisch mit Johannis-/Sommersonnenwendbräuchen verbunden. Verwendung: äußerlich auf einen Talisman oder kalten Kerzenhalter, niemals als Hautöl oder Badezusatz. Quellen: Hutton (1999); Kew POWO https://powo.science.kew.org/ ; BfR https://www.bfr.bund.de/ . Sicherheit: Johanniskraut kann die Lichtempfindlichkeit erhöhen; dieses Öl nicht auf die Haut geben. Ingwer kann reizen. Keine frischen Kräuter (Botulismus-/Mikrobenrisiko). Nicht einnehmen.',
    },
    {
      'title':'Ruhe-, Heilungs- & Erdungsöl',
      'purpose':'Symbolisches Pflege- und Ruheöl für Selbstfürsorge, Erdung und eine achtsame Pause. Es ist kein Arzneimittel und behandelt keine Erkrankung.',
      'ingredients':'100 ml Jojobaöl oder raffiniertes Sonnenblumenöl; 1 TL getrocknete Lavendelblüten; 1 TL getrocknete Ringelblumenblüten; 1 TL saubere, vollständig getrocknete Zedernholzspäne; Eichenmoos nur als Symbolbezug oder Duftrohstoff mit eindeutig geprüfter Kosmetikqualität und IFRA-Konformität – nicht als wild gesammelte Flechte in die Mazeration geben.',
      'method':'1. Trockenes Gefäß und getrocknete Zutaten vorbereiten. 2. Mit Trägeröl bedecken. 3. 2 Wochen dunkel mazerieren. 4. Fein abfiltern und beschriften. 5. Vor einer Hautanwendung Verträglichkeit an kleiner Stelle testen; bei Unsicherheit nur als Gegenstandsöl verwenden.',
      'preparation_time':'15 Minuten',
      'steeping_time':'2 Wochen',
      'shelf_life':'Maximal 3 Monate bei wasserfreier, sauberer Herstellung.',
      'storage':'Kühl, dunkel, luftdicht; Tropfeinsatz sauber halten.',
      'notes':'Zuordnung: Saturn oder Mond · abnehmender Mond/Neumond · Element Erde. Lavendel wird modern mit Ruhe, Ringelblume mit Regeneration und Zeder mit Beständigkeit verbunden; dies sind symbolische Zuordnungen, keine medizinischen Wirkversprechen. Verwendung: Amulett, Duftstein oder kalter Kerzenhalter. Nicht in Badewasser geben; Öl macht Wannen rutschig. Quellen: EMA/HMPC Lavendelblüten https://www.ema.europa.eu/en/medicines/herbal/lavandulae-flos ; EMA/HMPC Calendula https://www.ema.europa.eu/en/medicines/herbal/calendulae-flos ; Tisserand & Young (2014), https://www.eoilsafety.com/ . Sicherheit: Ringelblume kann bei Korbblütler-Allergie reagieren. Eichenmoos enthält je nach Rohstoff allergene Duftstoffe; nur geprüfte Kosmetikqualität. Keine frischen Kräuter in Öl (Botulismus-/Mikrobenrisiko). Nicht einnehmen.',
    },
  ];

  static Future<int> seed(Database db) async {
    final now=DateTime.now().toIso8601String();
    var inserted=0;
    await db.transaction((txn) async {
      for(final recipe in _recipes) {
        final found=await txn.query('recipes',columns:['id'],where:'title=? COLLATE NOCASE',whereArgs:[recipe['title']],limit:1);
        if(found.isNotEmpty) continue;
        final id=await txn.insert('recipes',{
          'title':recipe['title'],
          'recipe_type':'Öle & Salböle',
          'purpose':recipe['purpose'],
          'ingredients':recipe['ingredients'],
          'method':recipe['method'],
          'preparation_time':recipe['preparation_time'],
          'steeping_time':recipe['steeping_time'],
          'shelf_life':recipe['shelf_life'],
          'storage':recipe['storage'],
          'notes':recipe['notes'],
          'sources':'Siehe Quellenhinweise und Sicherheitsangaben in den Rezeptnotizen.',
          'ingredient_entry_ids':'[]',
          'created':now,
          'updated':now,
        });
        final urls=RegExp(r'https?://[^\s,;]+').allMatches(recipe['notes']!).map((m)=>m.group(0)!.replaceAll(RegExp(r'[.)]+$'), '')).toSet();
        for(final url in urls) {
          final existing=await txn.query('sources',columns:['id'],where:'url=?',whereArgs:[url],limit:1);
          final sourceId=existing.isNotEmpty
            ? existing.first['id'] as int
            : await txn.insert('sources',{
                'title':'Fachquelle zur Rezeptur: $url',
                'source_type':'Fachquelle / Rezept-Sicherheit',
                'author':'Siehe verlinkte Originalquelle',
                'year':'',
                'url':url,
                'tradition':'Magische Öle und Salböle',
                'locator':'',
                'notes':'Quelle wird im Rezeptkontext zur historischen Einordnung bzw. Sicherheit genannt.',
                'original_text':'',
                'created':now,
                'updated':now,
              });
          await txn.insert('source_links',{'source_id':sourceId,'target_type':'recipe','target_id':id},conflictAlgorithm:ConflictAlgorithm.ignore);
        }
        inserted++;
      }
    });
    return inserted;
  }
}

/// Individuelle Materialprofile für ausgewählte Harze.
const resinMaterialProfiles = <String, Map<String, String>>{
  'Kiefernharz': {
    'botanical_name':'Pinus spp. (Pinaceae; Art je nach Herkunft bestimmen)',
    'habitat':'Harz tritt an verletzten Stämmen und Ästen verschiedener Kiefernarten aus; Kiefern wachsen auf durchlässigen Böden von Küsten bis Gebirgen.',
    'parts_used':'Ausgehärtetes Stamm- oder Ast-Harz; nicht mit Kolophonium, Terpentin oder industriellen Harzmischungen gleichsetzen.',
    'properties':'Gelblich bis bernsteinfarben, klebrig bis spröde; Zusammensetzung variiert nach Kiefernart, Alter, Standort und Oxidation.',
    'season':'Harzaustritt kann während der Vegetationszeit zunehmen; keine pauschale Erntezeit. Bäume nicht absichtlich verletzen.',
    'body':'Naturkundetafel: Kiefer mit Nadelbündeln, Zapfen und Harzfluss an einer natürlichen Verletzungsstelle; Harzstück im Detail mit Verwitterungsschichten zeigen. Artbestimmung über Nadeln und Zapfen, nicht über das Harz allein.',
    'traditional_uses':'Kiefernharze wurden regional als Abdichtungs-, Kleb- und Werkstoff sowie als Räucherstoff verwendet. Moderne spirituelle Zuschreibungen sind regional uneinheitlich und keine nachgewiesenen Wirkungen.',
    'pairings':'Historisch in Harz- und Pechmischungen mit Wachs oder Ölen als Werkstoff genutzt; solche Mischungen sind nicht automatisch zum Räuchern geeignet. Keine unbekannten Lacke oder Kunstharze erhitzen.',
    'care':'Trocken, kühl und dicht verschlossen lagern; klebrige Stücke einzeln auf geeignetem Träger aufbewahren. Herkunft und Sammeldatum dokumentieren.',
    'safety':'Harz und Rauch können Haut und Atemwege reizen; Kontaktallergien sind möglich. Nicht auf offenen Flammen erhitzen, kleine Mengen und gute Lüftung; nur natürliches, eindeutig bestimmtes Harz verwenden.'
  },
  'Lärchenharz': {
    'botanical_name':'Larix decidua Mill. (Europäische Lärche; Handelsherkunft prüfen)',
    'habitat':'Lärchen wachsen in Gebirgswäldern und werden auch außerhalb der Alpen kultiviert. Harz tritt aus Rissen und Verletzungen der Rinde aus.',
    'parts_used':'Natürlich ausgetretenes und ausgehärtetes Harz; Gewinnung durch Verletzen lebender Bäume vermeiden.',
    'properties':'Harz meist gelblich bis bernsteinfarben, zäh und aromatisch; Handelsware kann gereinigt oder verarbeitet sein.',
    'season':'Austritt abhängig von Witterung und Baumzustand; keine feste Sammelsaison.',
    'body':'Bestimmungstafel: sommergrüne Nadelbüschel an Kurztrieben, kleine Zapfen und Harzfluss an der Rinde. Lärche wirft ihre Nadeln im Herbst ab – Unterscheidungsmerkmal zu Kiefer und Fichte.',
    'traditional_uses':'Lärchenharz wurde im Alpenraum traditionell als Werkstoff und in Salben- bzw. Pflasterzubereitungen verwendet. Historische Anwendung ist kein Beleg für sichere Eigenherstellung oder medizinische Wirksamkeit.',
    'pairings':'Als historischer Werkstoffbestandteil von Harz- und Salbenmischungen dokumentiert; keine eigenständige Rezeptur für Haut oder Wunden ableiten. Zum Räuchern nur ausdrücklich geeignete Qualität verwenden.',
    'care':'Trocken, kühl und lichtgeschützt lagern; vor Wärme schützen und Verunreinigungen vermeiden.',
    'safety':'Kann Kontaktdermatitis auslösen. Nicht auf Wunden oder Schleimhäute geben; Rauch kann Atemwege reizen. Keine selbst hergestellten Harzsalben als Arzneimittel verwenden.'
  },
  'Benzoe': {
    'botanical_name':'Styrax-Arten, insbesondere Styrax benzoin Dryand. und verwandte Handelsquellen; Herkunft prüfen',
    'habitat':'Harzliefernde Bäume der Gattung Styrax wachsen in tropischen Regionen Südostasiens; Handelsnamen und botanische Quellen variieren.',
    'parts_used':'Getrocknetes Balsamharz aus dem Stamm; als Stücke, Körner oder Pulver im Handel.',
    'properties':'Duftendes Balsamharz, meist gelblich bis rotbraun, mit vanilleähnlichen Noten; Zusammensetzung hängt von Art und Handelsqualität ab.',
    'season':'Gewinnung durch kontrollierte Harzernte in Anbaugebieten; keine mitteleuropäische Wildsammlung.',
    'body':'Materialtafel: Styrax-Baum, Rindenanschnitt und austretendes Harz; daneben Harzstücke und Bruchfläche. Handelsware nicht allein anhand der Farbe botanisch bestimmen.',
    'traditional_uses':'Benzoe wird als Duft- und Räucherstoff sowie als Rohstoff für Parfümerie und historische Zubereitungen verwendet. Zuschreibungen wie Wärme oder Geborgenheit sind moderne Symbolik, keine belegte Wirkung.',
    'pairings':'Duftlich wird Benzoe mit Weihrauch, Myrrhe und Gewürznoten kombiniert. Beim Erwärmen schmilzt es und kann haften; nur geeignetes Räuchergerät und geringe Mengen verwenden.',
    'care':'Trocken, kühl, dunkel und luftdicht lagern; vor Wärme und Feuchtigkeit schützen.',
    'safety':'Harzstaub und Rauch können reizen oder sensibilisieren. Nicht unverdünnt auf die Haut geben, nicht einnehmen und nicht in schlecht belüfteten Räumen verräuchern.'
  },
  'Dammar': {
    'botanical_name':'Dammarharze aus verschiedenen Dipterocarpaceae-Gattungen, z. B. Shorea spp.; Handelsquelle angeben',
    'habitat':'Harzliefernde Bäume wachsen in tropischen Wäldern Süd- und Südostasiens; Dammar ist ein Handelsname für mehrere botanische Quellen.',
    'parts_used':'Getrocknetes natürliches Harz in Stücken oder Granulat.',
    'properties':'Meist hellgelb bis blassbraun, spröde bis glasig; wird traditionell als Lackrohstoff und Räucherharz gehandelt.',
    'season':'Ernte und Handelsqualität hängen von Art, Herkunft und lokaler Forstwirtschaft ab.',
    'body':'Materialtafel: Baum und Harzfluss am Stamm, daneben transparente bis gelbliche Harzstücke. Die Tafel muss die konkrete botanische Quelle der abgebildeten Handelsware nennen, sofern bekannt.',
    'traditional_uses':'Dammar wird in Südostasien als Werkstoffharz und international als Lack- und Räucherrohstoff verwendet. Symbolische Bedeutungen wie Licht oder Klarheit sind moderne, nicht einheitlich belegte Zuschreibungen.',
    'pairings':'In Lacken und Firnissen mit geeigneten Lösungsmitteln verarbeitet; das ist keine Räucherrezeptur. Beim Verräuchern nur ausdrücklich dafür deklarierte Ware in kleinen Mengen einsetzen.',
    'care':'Kühl, trocken, dunkel und luftdicht lagern; vor Wärme schützen und von Lebensmitteln getrennt halten.',
    'safety':'Harz kann beim Erhitzen schmelzen und heiß spritzen. Rauch und Dämpfe können reizen; gute Lüftung, hitzefeste Unterlage und niemals unbeaufsichtigt verwenden.'
  },
  'Copal': {
    'botanical_name':'Handelsname für verschiedene fossile oder rezente Harze, u. a. aus Bursera spp. und Hymenaea spp.; Quelle genau prüfen',
    'habitat':'Botanische Herkunft je nach Handelsware in Mittelamerika, Südamerika, Afrika oder anderen tropischen Regionen; Copal bezeichnet keine einzelne Pflanzenart.',
    'parts_used':'Harzstücke; fossile, halb-fossile und frischere Harze können unter demselben Handelsnamen verkauft werden.',
    'properties':'Farbe von blassgelb bis dunkelbraun; Härte, Löslichkeit und Duft unterscheiden sich stark nach Alter und Herkunft.',
    'season':'Keine einheitliche Saison; Herkunfts- und Erntemethode sind produktspezifisch.',
    'body':'Bestimmungstafel: Handelsformen nebeneinander mit Kennzeichnung „rezentes Harz“, „halbfossil“ oder „fossil“, sofern die Herkunft belegt ist. Ohne Provenienz keine botanische Art behaupten.',
    'traditional_uses':'Copalharze wurden in verschiedenen mesoamerikanischen Kulturen als Räucher- und Opfergabe verwendet; konkrete Traditionen und Arten unterscheiden sich. Moderne allgemeine Reinigungs- oder Schutzdeutungen nicht als einheitliche indigene Praxis darstellen.',
    'pairings':'Traditionelle Mischungen sind kultur- und regionsgebunden. Keine pauschale Rezeptur aus Internet-Symbolik ableiten; zunächst Materialherkunft und Brennverhalten prüfen.',
    'care':'Trocken, dunkel und luftdicht lagern; jedes Stück nach Händler, Herkunft und Handelsbezeichnung etikettieren.',
    'safety':'Rauch enthält Feinstaub und potenziell reizende Stoffe. Nur ausdrücklich als Räucherware verkauftes Harz verwenden, sehr sparsam und gut belüftet; bei Atemwegsproblemen auf Verbrennung verzichten.'
  },
  'Labdanum': {
    'botanical_name':'Cistus ladanifer L. und verwandte Cistus-Arten (Cistaceae); Handelsherkunft prüfen',
    'habitat':'Zistrosen wachsen in mediterranen, sonnigen und trockenen Buschlandschaften auf nährstoffarmen Böden.',
    'parts_used':'Aromatisches Harz bzw. klebriges Exsudat von Blättern und jungen Zweigen; als Rohharz, Absolue oder Duftstoff verarbeitet.',
    'properties':'Dunkelbraunes, stark aromatisches Harz mit balsamisch-ledrigen Duftnoten. Labdanum-Absolue ist ein verarbeitetes Duftprodukt und nicht identisch mit Rohharz.',
    'season':'Harzgewinnung und Verarbeitung sind regional und technisch unterschiedlich; keine pauschale Sammelanleitung.',
    'body':'Naturkundetafel: Cistus ladanifer mit gegenständigen, harzreichen Blättern und auffälligen weißen Blüten mit dunklem Basalfleck; Rohharz und Absolue als unterschiedliche Handelsformen zeigen.',
    'traditional_uses':'Labdanum wurde im Mittelmeerraum als Duft- und Räucherstoff sowie in der Parfümerie genutzt. Moderne Zuordnungen zu Erdung oder Schutz sind symbolisch und nicht als historische Einheit belegt.',
    'pairings':'In der Parfümerie mit Holz-, Harz- und Gewürznoten kombiniert. Rohharz, Tinktur und Absolue besitzen unterschiedliche Konzentrationen und Lösungsmittel; nicht austauschbar.',
    'care':'Dicht verschlossen, kühl und lichtgeschützt lagern; klebrige Ware vor Wärme schützen und eindeutig beschriften.',
    'safety':'Rohharz und Duftkonzentrate können Hautreizungen oder Sensibilisierung verursachen. Nicht unverdünnt auftragen oder einnehmen; beim Erhitzen Rauchbelastung minimieren.'
  },
  'Mastix': {
    'botanical_name':'Pistacia lentiscus L. (Anacardiaceae)',
    'habitat':'Immergrüner Strauch oder kleiner Baum des Mittelmeerraums; hochwertiges Mastixharz stammt besonders von der griechischen Insel Chios.',
    'parts_used':'Getrocknete Harztränen aus kontrolliert angeritzter Rinde; Gewinnung ist eine spezialisierte Kulturpraxis.',
    'properties':'Kleine, meist helle bis gelbliche Harztränen mit aromatischem Geschmack und Duft; wird als Gewürz, Kaugummiharz und Werkstoff genutzt.',
    'season':'Harzernte traditionell in der warmen Jahreszeit; konkrete Zeit und Methode sind regional geregelt.',
    'body':'Naturkundetafel: Pistacia lentiscus mit gefiederten immergrünen Blättern, kleinen Blütenständen und Harztränen auf hellem Sammelboden. Handelsware als einzelne klare bis gelbliche Tränen zeigen.',
    'traditional_uses':'Mastix wird im östlichen Mittelmeerraum traditionell als Aromastoff, Kaugummiharz und in handwerklichen Anwendungen genutzt. Medizinische Studien zu standardisierten Produkten sind nicht auf beliebige Harzstücke übertragbar.',
    'pairings':'Kulinarisch in kleinen Mengen in Süßspeisen und Getränken bestimmter regionaler Küchen; in Parfümerie mit Harz- und Holznoten. Nicht mit Kunstharzen verwechseln.',
    'care':'Trocken, kühl und luftdicht lagern; vor Wärme schützen. Lebensmittelware getrennt von Räucher- und Bastelmaterial aufbewahren.',
    'safety':'Kann bei empfindlichen Personen Kontaktallergien auslösen. Nur Lebensmittelqualität essen; Räucherrauch kann reizen. Keine medizinische Selbstbehandlung aus allgemeinen Produktbeschreibungen ableiten.'
  },
};

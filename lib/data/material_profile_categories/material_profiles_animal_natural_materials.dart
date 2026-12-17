/// Ergänzende Profile für Naturmaterialien und tierische Fundstücke.
/// Symbolische Deutungen sind ausdrücklich von Artenschutz und Sachkunde getrennt.
const animalFindMaterialProfiles = <String, Map<String, String>>{
  'Schwungfeder': {
    'properties':'Lange, asymmetrische Konturfeder des Flügels; Außen- und Innenfahne unterscheiden sich in Breite und Steifigkeit.',
    'body':'Naturkundliche Tafel: Federkiel, Spule, Fahnen, Äste und Häkchen; Größenmaßstab nur bei vermessener Feder ergänzen.',
    'traditional_uses':'Federn wurden regional als Schreib-, Schmuck- und Handwerksmaterial genutzt. Symbolische Bedeutungen sind kulturabhängig.',
    'pairings':'Nur legal erworbene, eindeutig dokumentierte Fundstücke; keine Zuordnung zu einer Vogelart ohne Bestimmungsnachweis.',
    'care':'Trocken, staubarm und lichtgeschützt in säurefreier Hülle lagern; nicht waschen oder chemisch behandeln.',
    'safety':'In Deutschland dürfen Federn vieler wildlebender europäischer Vogelarten nicht einfach gesammelt oder behalten werden. Besonders Greifvögel, Eulen und streng geschützte Arten: Besitz- und Vermarktungsverbote beachten. Im Zweifel liegen lassen und Naturschutzbehörde fragen.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; Gesetze im Internet – Bundesnaturschutzgesetz: https://www.gesetze-im-internet.de/bnatschg_2009/'
  },
  'Steuerfeder': {
    'properties':'Konturfeder des Schwanzes; meist annähernd symmetrische Fahne, Form und Länge artspezifisch.',
    'body':'Naturkundliche Tafel: symmetrische Fahne, Kiel und Spule; Artbestimmung anhand belastbarer Vergleichsliteratur.',
    'traditional_uses':'Steuerfedern wurden historisch als Zier- und Handwerksmaterial verwendet; Symbolik ist nicht universell.',
    'pairings':'Nur dokumentierte, rechtmäßig erworbene Exemplare; keine Federn aus Nestern oder von lebenden Tieren entnehmen.',
    'care':'Trocken, lichtgeschützt und in säurefreier Hülle aufbewahren.',
    'safety':'Die Schutzvorschriften des Bundesnaturschutzgesetzes und der EU-Vogelschutzrichtlinie können Besitz und Weitergabe verbieten. Eine gefundene Feder ist nicht automatisch frei sammelbar.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; EU – Birds Directive: https://environment.ec.europa.eu/topics/nature-and-biodiversity/birds-directive_en'
  },
  'Daunenfeder': {
    'properties':'Weiche, lockere Feder mit reduziertem Kiel und langen, nicht verhakten Federästen; dient der Wärmeisolierung.',
    'body':'Naturkundliche Tafel: lockere Federäste und feine Bogenstrahlen; Vergrößerung kennzeichnen.',
    'traditional_uses':'Daunen werden als Füllmaterial genutzt; Herkunft und Tierwohlstandard sind bei Handelsware zu dokumentieren.',
    'pairings':'Für Sammlungen nur gekennzeichnete, rechtmäßig erworbene Ware oder nachweislich zulässige Funde.',
    'care':'Trocken und gut belüftet lagern; bei Schädlingsbefall nicht mit Haushaltsinsektiziden behandeln.',
    'safety':'Wildvogelfedern unterliegen je nach Art Schutz- und Besitzregeln. Staub und Milben können Allergien auslösen; Fundstücke hygienisch nicht ungeprüft ins Wohnumfeld bringen.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; EU Birds Directive: https://environment.ec.europa.eu/topics/nature-and-biodiversity/birds-directive_en'
  },
  'Eierschale': {
    'properties':'Kalkhaltige, poröse Schale; Farbe, Muster und Größe variieren stark zwischen Vogelarten.',
    'body':'Naturkundliche Tafel: stumpfes und spitzes Ende, Porenstruktur und Schalenmembran; Art nicht allein anhand der Farbe behaupten.',
    'traditional_uses':'Eierschalen wurden regional als Dünger, Pigmentträger und Bastelmaterial genutzt; Bräuche unterscheiden sich.',
    'pairings':'Nur Schalen aus legaler, nachvollziehbarer Quelle; Vogeleierschalen aus Nestern nicht entnehmen.',
    'care':'Vor Aufbewahrung vollständig trocknen; bei möglicher Lebensmittelkontamination hygienisch reinigen und getrennt lagern.',
    'safety':'Wildvogeleier und ihre Schalen sind nach deutschem und europäischem Naturschutzrecht besonders geschützt. Keine Schalen aus Nestern sammeln oder kaufen, wenn Herkunft und Legalität unklar sind.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; Bundesnaturschutzgesetz § 44: https://www.gesetze-im-internet.de/bnatschg_2009/__44.html'
  },
  'Geweihabwurf': {
    'properties':'Jährlich abgeworfene knöcherne Geweihstangen von Hirschen; Verzweigung und Rosenstock sind artspezifisch.',
    'body':'Naturkundliche Tafel: Rosenstock, Augsprosse, Eissprosse, Mittelsprosse und Enden nur für die bestimmte Hirschart beschriften.',
    'traditional_uses':'Geweih wurde historisch als Werkzeug-, Knopf- und Schnitzmaterial verwendet; Jagd- und Trophäenbräuche sind regional verschieden.',
    'pairings':'Fundort und Datum dokumentieren; vor Mitnahme örtliche Regeln und Grundeigentum klären.',
    'care':'Trocken, stabil und vor direkter Sonne lagern; lose Oberflächen nicht lackieren.',
    'safety':'Nicht in Wildruhezonen oder Schutzgebieten suchen. Abwurfstangen können jagd- und eigentumsrechtlichen Regeln unterliegen; keine Tiere verfolgen oder aufscheuchen.',
    'sources':'BfN – Schutzgebiete und Artenschutz: https://www.bfn.de/ ; Deutscher Jagdverband: https://www.jagdverband.de/'
  },
  'Knochenfund': {
    'properties':'Knochengewebe mit kompakter Außenschicht und schwammartigem Innenbau; Form allein erlaubt selten sichere Artbestimmung.',
    'body':'Naturkundliche Tafel: Diaphyse, Epiphyse, Gelenkfläche und Spongiosa als allgemeine Anatomiebegriffe; keine Artzuweisung ohne Fachbestimmung.',
    'traditional_uses':'Knochen wurden in vielen Regionen als Werkstoff genutzt; konkrete Fundgeschichte und Kulturzuordnung müssen belegt sein.',
    'pairings':'Fundort fotografieren und dokumentieren; bei archäologischem oder ungewöhnlichem Fund Fachbehörde kontaktieren.',
    'care':'Unbekannte Knochen nicht reinigen, kochen, bleichen oder schleifen; Fund in geschlossener, beschrifteter Verpackung isolieren.',
    'safety':'Nicht anfassen, wenn Verwesungsreste, Blut, Krankheitserreger oder unbekannte Chemikalien möglich sind. Archäologische Funde und Teile geschützter Arten können melde- oder genehmigungspflichtig sein.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; Niedersächsisches Landesamt für Denkmalpflege: https://denkmalpflege.niedersachsen.de/'
  },
  'Wirbelknochen': {
    'properties':'Wirbel mit Wirbelkörper, Wirbelbogen und artspezifischen Fortsätzen; Form variiert entlang der Wirbelsäule.',
    'body':'Naturkundliche Tafel: Wirbelkörper, Wirbelloch, Dorn- und Querfortsatz; Hals-, Brust- und Lendenwirbel unterscheiden.',
    'traditional_uses':'Knochenobjekte wurden regional handwerklich verarbeitet; ohne Fundkontext keine historische Zuschreibung vornehmen.',
    'pairings':'Nur legaler, sicher bestimmter Fund; nicht als Ritual- oder Schmuckmaterial verwenden, solange Herkunft unklar ist.',
    'care':'Trocken und getrennt lagern; nicht mechanisch bearbeiten oder mit Haushaltsbleiche behandeln.',
    'safety':'Artenschutz-, Jagd-, Eigentums- und Denkmalschutzrecht beachten. Unbekannte Knochen können hygienisch belastet sein; bei Verdacht auf menschliche Überreste sofort Polizei verständigen und nicht berühren.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; NLD Niedersachsen: https://denkmalpflege.niedersachsen.de/'
  },
  'Schneckengehäuse': {
    'properties':'Kalkschaliges Gehäuse mit Windungen, Mündung und Spitze; Form und Skulptur sind wichtige Bestimmungsmerkmale.',
    'body':'Naturkundliche Tafel: Apex, Windungen, Naht, Mündung und Nabel; Maßstab und Fundort notieren.',
    'traditional_uses':'Gehäuse wurden regional als Schmuck und Sammelobjekte genutzt; Symbolik variiert nach Kultur und Art.',
    'pairings':'Nur leere, gereinigte Gehäuse häufiger, nicht geschützter Arten; lebende Tiere nicht entnehmen.',
    'care':'Schonend trocken reinigen; säurefrei und stoßgeschützt lagern.',
    'safety':'Einige Schneckenarten sind geschützt oder invasiv; keine lebenden Tiere sammeln oder transportieren. Gehäuse unbekannter Herkunft nicht als Beleg einer bestimmten Art ausgeben.',
    'sources':'BfN – Artenschutz: https://www.bfn.de/thema/artenschutz ; GBIF – Mollusca: https://www.gbif.org/'
  },
  'Muschelschale': {
    'properties':'Zweiteilige kalkige Schale mit Wirbel, Schloss, Scharnierband und Wachstumsringen; Artmerkmale variieren.',
    'body':'Naturkundliche Tafel: linke/rechte Klappe, Wirbel, Schloss, Mantellinie und Wachstumsringe.',
    'traditional_uses':'Muschelschalen wurden regional als Schmuck, Werkzeug und Kalkrohstoff genutzt; Fundort und Art sind entscheidend.',
    'pairings':'Nur leere, häufige und legal gesammelte Schalen; Küsten- und Schutzgebietsregeln beachten.',
    'care':'Salzreste mit sauberem Wasser entfernen, vollständig trocknen und trocken lagern.',
    'safety':'Lebende Muscheln nicht entnehmen. In Nationalparks und Schutzgebieten gelten oft Sammelverbote; fremde oder invasive Arten nicht verbreiten.',
    'sources':'BfN – Meeresschutz: https://www.bfn.de/thema/meere ; GBIF – Mollusca: https://www.gbif.org/'
  },
};

const everydayNaturalMaterialProfiles = <String, Map<String, String>>{
  'Rapswachs': {
    'properties':'Pflanzenwachs aus Rapsöl; Zusammensetzung und Schmelzverhalten hängen von Raffination und Mischung ab.',
    'body':'Materialtafel: Wachsflocken, Block und Schmelzprobe; Schmelzpunkt nur für das konkrete Produkt angeben.',
    'traditional_uses':'Modernes Kerzen- und Kosmetikwachs; keine jahrhundertealte Volksbrauchtradition behaupten.',
    'pairings':'Docht und Duftstoffe nur nach Herstellerangaben kombinieren; Rezeptur dokumentieren.',
    'care':'Kühl, trocken und lichtgeschützt lagern.',
    'safety':'Nicht zum Verzehr. Geschmolzenes Wachs verursacht Verbrennungen; nie unbeaufsichtigt erhitzen und nicht mit Wasser löschen.',
    'sources':'European Candle Manufacturers Association: https://candleseurope.com/ ; ECHA: https://echa.europa.eu/'
  },
  'Steinsalz': {
    'properties':'Natürliches Halit-Gestein, überwiegend Natriumchlorid; Farbe und Begleitminerale variieren.',
    'body':'Mineralogische Tafel: kubische Kristallform, Spaltbarkeit und körnige Aggregate; Herkunft und Begleitminerale nennen.',
    'traditional_uses':'Salz war historisch ein wichtiges Konservierungs- und Handelsgut; regionale Salzgewinnung prägt lokale Geschichte.',
    'pairings':'Lebensmittelqualität nicht aus der Optik ableiten; technische oder dekorative Ware nicht essen.',
    'care':'Trocken lagern und vor Feuchtigkeit schützen.',
    'safety':'Staub nicht einatmen; große Mengen Natriumchlorid sind gesundheitsschädlich. Unbekannte Mineralproben nicht ablecken oder in Trinkwasser geben.',
    'sources':'BGR – Rohstoffe: https://www.bgr.bund.de/ ; Mindat – Halite: https://www.mindat.org/min-1804.html'
  },
  'Tonerde': {
    'properties':'Uneinheitlicher Sammelbegriff für tonige, aluminium- und silikatreiche Erden; mineralische Zusammensetzung muss bestimmt werden.',
    'body':'Materialtafel: Korngröße, Schichtung und plastische Verformbarkeit; Mineralbestand nur nach Analyse angeben.',
    'traditional_uses':'Tonige Erden wurden regional für Keramik, Bau und Körperpflege genutzt; konkrete Anwendungen sind materialabhängig.',
    'pairings':'Nicht mit kosmetischer oder pharmazeutischer Qualität gleichsetzen; nur geprüfte Produkte äußerlich verwenden.',
    'care':'Trocken, staubdicht und getrennt von Lebensmitteln lagern.',
    'safety':'Feinen Staub nicht einatmen. Ungeprüfte Erde kann Schwermetalle, Mikroorganismen oder andere Verunreinigungen enthalten; nicht essen oder auf verletzte Haut geben.',
    'sources':'BGR – Boden und Rohstoffe: https://www.bgr.bund.de/ ; Umweltbundesamt – Boden: https://www.umweltbundesamt.de/themen/boden-landwirtschaft'
  },
  'Heilerde': {
    'properties':'Aufbereitete mineralische Tonerde; Zusammensetzung und Reinheit unterscheiden sich je nach zugelassenem Produkt.',
    'body':'Materialtafel: feines Pulver, Feuchtebindung und Produktdeklaration; keine pauschale Mineralformel angeben.',
    'traditional_uses':'Historische und moderne Verwendung als äußerlich angewendetes Pflegeprodukt; Wirkaussagen nur anhand konkreter Produktzulassung.',
    'pairings':'Nur nach Packungsangabe und für den ausgewiesenen Anwendungsweg verwenden.',
    'care':'Originalverpackung trocken verschlossen halten.',
    'safety':'Nicht jede Heilerde ist zur Einnahme zugelassen. Staub vermeiden; bei Hautreaktion absetzen. Arzneimittel können durch gleichzeitige orale Einnahme gebunden werden – Packungsbeilage beachten.',
    'sources':'BfArM: https://www.bfarm.de/ ; BVL: https://www.bvl.bund.de/'
  },
  'Kaolin': {
    'properties':'Weißes, feinkörniges Gestein mit hohem Kaolinit-Anteil; wichtiger Rohstoff für Porzellan, Papier und technische Anwendungen.',
    'body':'Mineralogische Tafel: plättchenförmige Kaolinitkristalle, Aggregat und Pulverprobe; Reinheit nicht visuell behaupten.',
    'traditional_uses':'Kaolin ist seit Jahrhunderten Rohstoff der Keramik- und Porzellanherstellung.',
    'pairings':'Nur geprüfte kosmetische Qualität für Hautprodukte; technische Ware getrennt halten.',
    'care':'Staubdicht und trocken lagern.',
    'safety':'Pulverstaub nicht einatmen. Nur ausdrücklich lebensmittel- oder arzneimittelgeeignete Qualität darf entsprechend ihrer Kennzeichnung verwendet werden.',
    'sources':'BGR – Rohstoffe: https://www.bgr.bund.de/ ; Mindat – Kaolinite: https://www.mindat.org/min-2156.html'
  },
  'Lehm': {
    'properties':'Natürliches Gemisch aus Ton, Schluff und Sand; Eigenschaften hängen von Korngrößen und Mineralbestand ab.',
    'body':'Materialtafel: Korngrößenfraktionen, Schichtung und feuchter Handformtest; regionale Probe kennzeichnen.',
    'traditional_uses':'Lehm wurde regional für Stampflehm, Fachwerkfüllungen, Lehmputz und Ofenbau genutzt.',
    'pairings':'Für Bauzwecke analysieren; für Körperkontakt nur geprüfte Produkte verwenden.',
    'care':'Vor Feuchtigkeit und Kontamination schützen; Proben in dichtem Behälter beschriften.',
    'safety':'Ungeprüfter Boden kann Schadstoffe, Parasiten und Krankheitserreger enthalten. Staub nicht einatmen und nicht auf offene Haut auftragen.',
    'sources':'Umweltbundesamt – Boden: https://www.umweltbundesamt.de/themen/boden-landwirtschaft ; BGR: https://www.bgr.bund.de/'
  },
  'Quarzsand': {
    'properties':'Sand mit hohem Anteil an Quarzkörnern (Siliziumdioxid); Korngröße und Reinheit sind produktabhängig.',
    'body':'Mineralogische Tafel: gerundete und kantige Körner, Korngrößenmaßstab und Quarzbruchstück.',
    'traditional_uses':'Quarzsand wird historisch und heute für Glas, Mörtel, Gießerei und Filtertechnik eingesetzt.',
    'pairings':'Nur gewaschene, für den jeweiligen Zweck deklarierte Ware verwenden.',
    'care':'Staubdicht lagern; trocken halten.',
    'safety':'Feiner kristalliner Quarzstaub kann bei wiederholtem Einatmen Silikose und Lungenkrebs verursachen. Nicht trocken fegen, schleifen oder staubend umfüllen; nur staubarme, geeignete Verfahren.',
    'sources':'BAuA – Quarzfeinstaub: https://www.baua.de/ ; ECHA – Silica: https://echa.europa.eu/'
  },
  'Holzkohle': {
    'properties':'Kohlenstoffreiches Produkt aus thermischer Verkohlung von Holz bei Sauerstoffmangel; Qualität und Ascheanteil variieren.',
    'body':'Materialtafel: poröse Zellstruktur, Bruchflächen und Holzstruktur; Brennstoffqualität kennzeichnen.',
    'traditional_uses':'Holzkohle wurde historisch zum Schmieden, Kochen und als Zeichen- bzw. Pigmentmaterial genutzt.',
    'pairings':'Räucher- oder Grillkohle nur für ausdrücklich vorgesehene Geräte; keine unbekannten Kohlen verwenden.',
    'care':'Trocken und fern von Zündquellen lagern.',
    'safety':'Kohlenmonoxid entsteht bei Verbrennung und ist lebensgefährlich. Niemals in Innenräumen, Zelten oder schlecht belüfteten Bereichen verwenden. Glut vollständig löschen.',
    'sources':'Umweltbundesamt – Kohlenmonoxid: https://www.umweltbundesamt.de/ ; BAuA: https://www.baua.de/'
  },
  'Birkenkohle': {
    'properties':'Holzkohle aus Birkenholz; die Holzart allein garantiert keine besondere Reinheit oder medizinische Qualität.',
    'body':'Materialtafel: poröse Kohlenstruktur und Holzgefäßreste; Herstellungsverfahren dokumentieren.',
    'traditional_uses':'Holzkohle wurde als Brennstoff und schwarzes Zeichenpigment genutzt; medizinische Aktivkohle ist ein gesondert hergestelltes Produkt.',
    'pairings':'Nicht mit Aktivkohle oder Grillkohle gleichsetzen.',
    'care':'Trocken und staubdicht lagern.',
    'safety':'Staub nicht einatmen. Verbrennung erzeugt Kohlenmonoxid; nur im Freien und in dafür zugelassenen Anlagen verwenden. Nicht selbst medizinisch einnehmen.',
    'sources':'Umweltbundesamt: https://www.umweltbundesamt.de/ ; BAuA: https://www.baua.de/'
  },
  'Kork': {
    'properties':'Elastisches, leichtes Rindengewebe der Korkeiche (Quercus suber), überwiegend suberinreich.',
    'body':'Materialtafel: Korkrinde, Querschnitt mit Poren und Zellstruktur; Herkunft aus nachhaltiger Ernte dokumentieren.',
    'traditional_uses':'Kork wird seit Jahrhunderten für Flaschenverschlüsse, Dämmung und Schwimmkörper verwendet.',
    'pairings':'Nur saubere, unbehandelte Korkstücke für Bastel- und Sammlungszwecke.',
    'care':'Trocken und luftig lagern; Schimmelbildung vermeiden.',
    'safety':'Staub beim Schneiden nicht einatmen; verschimmelte oder chemisch behandelte Stücke entsorgen.',
    'sources':'Kew POWO – Quercus suber: https://powo.science.kew.org/results?q=Quercus%20suber ; European Forest Institute: https://efi.int/'
  },
  'Baumwolle': {
    'properties':'Samenhaarfasern verschiedener Gossypium-Arten; Faserlänge und Verarbeitung variieren.',
    'body':'Materialtafel: Samenhaare, Faserbündel und gesponnener Faden; Textilart und Behandlung kennzeichnen.',
    'traditional_uses':'Baumwolle ist ein historisch bedeutender Textilrohstoff; Anbau- und Handelsgeschichte ist regional und kolonial geprägt.',
    'pairings':'Ungefärbte, unbehandelte Baumwolle für Sammlungen bevorzugen.',
    'care':'Trocken und sauber lagern; vor Motten und Schimmel schützen.',
    'safety':'Staub und Textilhilfsmittel können reizen; unbekannte Färbungen oder Imprägnierungen nicht auf Haut oder in Räucherwerk verwenden.',
    'sources':'Kew POWO – Gossypium: https://powo.science.kew.org/results?q=Gossypium ; European Environment Agency: https://www.eea.europa.eu/'
  },
  'Leinen': {
    'properties':'Bastfaser aus den Stängeln des Gemeinen Leins (Linum usitatissimum).',
    'body':'Materialtafel: Flachsstängel, Bastfaserbündel, Garn und Gewebe; Faseraufschluss beschreiben.',
    'traditional_uses':'Leinen ist ein seit Jahrtausenden genutzter Textilrohstoff in Europa, Nordafrika und Westasien.',
    'pairings':'Ungefärbtes Gewebe als Archiv- und Verpackungsmaterial; Säurefreiheit bei langfristiger Aufbewahrung prüfen.',
    'care':'Trocken, sauber und lichtgeschützt lagern.',
    'safety':'Staub und Appreturen können reizen; behandelte Stoffe nicht verbrennen oder für Lebensmittelkontakt verwenden.',
    'sources':'Kew POWO – Linum usitatissimum: https://powo.science.kew.org/results?q=Linum%20usitatissimum ; European Environment Agency: https://www.eea.europa.eu/'
  },
  'Jute': {
    'properties':'Bastfaser aus Corchorus-Arten; grob, ligninreich und biologisch abbaubar.',
    'body':'Materialtafel: Stängel, Faserbündel und Gewebe; Faserstärke und Webbindung darstellen.',
    'traditional_uses':'Jute wird seit dem 19. Jahrhundert industriell für Säcke, Seile und Verpackungen genutzt.',
    'pairings':'Nur unbehandelte, geruchsfreie Ware für Archivzwecke verwenden.',
    'care':'Trocken und gut belüftet lagern; vor Feuchte schützen.',
    'safety':'Staub und Schimmelsporen können Atemwege reizen. Behandelte Säcke können Rückstände enthalten und sind nicht für Lebensmittelkontakt geeignet.',
    'sources':'Kew POWO – Corchorus: https://powo.science.kew.org/results?q=Corchorus ; FAO: https://www.fao.org/'
  },
  'Schafwolle': {
    'properties':'Keratinfasern aus dem Vlies von Schafen; Kräuselung, Faserfeinheit und Lanolingehalt variieren.',
    'body':'Materialtafel: Wollfaser mit Schuppenstruktur, Faserbündel und gesponnenes Garn.',
    'traditional_uses':'Wolle ist ein zentraler europäischer Textil- und Handelsrohstoff; regionale Verarbeitungstraditionen unterscheiden sich.',
    'pairings':'Nur gereinigte, trockene und rückverfolgbare Wolle lagern.',
    'care':'Motten- und feuchtigkeitsgeschützt lagern; regelmäßig auf Schädlingsbefall prüfen.',
    'safety':'Rohwolle kann Staub, Milben, Lanolin und mikrobielle Verunreinigungen enthalten. Nicht ungewaschen auf gereizte Haut legen.',
    'sources':'FAO – Sheep and wool: https://www.fao.org/ ; ECHA: https://echa.europa.eu/'
  },
  'Seide': {
    'properties':'Proteinbasierte Naturfaser, meist aus Kokons des domestizierten Seidenspinners (Bombyx mori).',
    'body':'Materialtafel: Kokon, Filament, gezwirnte Seide und Gewebe; Herkunft und Produktionsart kennzeichnen.',
    'traditional_uses':'Seide prägte über Jahrhunderte Handelsrouten und Textilkulturen in Asien und Europa.',
    'pairings':'Für Archivzwecke ungefärbte, rückverfolgbare Seide bevorzugen.',
    'care':'Vor Licht, Feuchtigkeit und Motten schützen; nicht nass reiben.',
    'safety':'Farbstoffe, Appreturen und Reinigungsmittel können reizen. Alte oder unbekannte Textilien nicht verbrennen oder auf die Haut legen.',
    'sources':'FAO: https://www.fao.org/ ; Victoria and Albert Museum – Textiles: https://www.vam.ac.uk/collections/textiles'
  },
  'Muschelkalk': {
    'properties':'Sedimentgestein aus überwiegend karbonatischen Schalen- und Skelettresten; regional auch stratigraphische Bezeichnung.',
    'body':'Geologische Tafel: Fossilbruchstücke, Kalkmatrix und Schichtung; Fundregion und geologischen Kontext ergänzen.',
    'traditional_uses':'Muschelkalk wurde regional als Bau- und Werkstein verwendet; die Nutzung ist ortsgebunden.',
    'pairings':'Nur legal entnommene Handstücke; Fossilien und Fundorte können geschützt sein.',
    'care':'Trocken lagern; Säuren vermeiden, da Carbonat reagiert.',
    'safety':'Staub nicht einatmen; bei unbekannten Proben keine Säuretests in Innenräumen durchführen. Entnahme in Schutzgebieten und an Naturdenkmalen unterlassen.',
    'sources':'BGR – Geologie: https://www.bgr.bund.de/ ; LBEG Niedersachsen: https://www.lbeg.niedersachsen.de/'
  },
};

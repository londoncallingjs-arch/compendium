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

  static const Map<String, Map<String, String>> _groupGuidance = {
    'Kräuter und Wildpflanzen': {
      'traditional_uses':'Traditionelle Küchen-, Duft- und Brauchverwendungen sind artspezifisch. Vor Tee, Tinktur, Salbe oder Räucherung müssen Art, Pflanzenteil, Zubereitung und Gegenanzeigen einzeln geprüft werden. Der Katalogeintrag ist keine Freigabe zur Einnahme.',
      'pairings':'Mischungen erst nach Prüfung jeder einzelnen Art, des Pflanzenteils und der Zubereitungsform planen. Ähnliche Namen bedeuten nicht gleiche Verträglichkeit. Unbekannte Wildpflanzen nicht kombinieren oder anwenden.',
      'care':'Nur eindeutig bestimmte Pflanzen aus unbelastetem Gebiet sammeln. Pflanzenteile getrennt beschriften, luftig und schattig trocknen und vollständig trocken, dunkel sowie dicht verschlossen lagern. Schimmel oder muffigen Geruch als Verderb behandeln.',
      'safety':'Verwechslungen, Allergien, Wechselwirkungen, Schwangerschaft, Kinder und Haustiere berücksichtigen. Keine Wildpflanze allein anhand eines Namens oder Fotos verzehren. Giftige Arten und Arzneipflanzen benötigen eine eigene fachliche Sicherheitsprüfung.',
      'body':'Bestimmungsnotiz: wissenschaftlichen Namen, Standort, Wuchsform, Blätter, Blüten, Früchte und Erntezeit dokumentieren. Eine sichere Artbestimmung ist anhand des Katalognamens allein nicht möglich.',
    },
    'Bäume und Sträucher': {
      'traditional_uses':'Blätter, Blüten, Rinde, Holz und Früchte haben je nach Baumart unterschiedliche volkskundliche, handwerkliche und kulinarische Rollen. Keine Nutzung von Rinde, Beeren oder Holz ohne sichere Art- und Pflanzenteilbestimmung.',
      'pairings':'Materialien getrennt nach Pflanzenteil und Zweck beurteilen. Harze, Rinden und Früchte nicht pauschal als austauschbare Räucher- oder Genussstoffe behandeln.',
      'care':'Holz und trockene Pflanzenteile trocken, luftig und vor Schädlingen geschützt lagern. Frische Früchte zeitnah verarbeiten; Schimmel und Schädlingsbefall aussortieren.',
      'safety':'Einige Zier- und Wildgehölze besitzen giftige Blätter, Samen oder Früchte. Keine unbekannten Beeren probieren; geschützte Arten und Sammelverbote beachten.',
      'body':'Bestimmungsnotiz: Wuchsform, Knospen, Blattstellung, Blattrand, Rinde, Blüten und Früchte getrennt dokumentieren. Standort und Jahreszeit ergänzen.',
    },
    'Blüten, Blätter und Zierpflanzen': {
      'traditional_uses':'Blüten und Blätter werden in Brauch, Dekoration und moderner Symbolpraxis verwendet. Essbare oder kosmetische Nutzung ist nur bei sicher bestimmter, unbehandelter und ausdrücklich geeigneter Ware vertretbar.',
      'pairings':'Duft- und Symbolmischungen sparsam gestalten. Zierpflanzen können giftig oder mit Pflanzenschutzmitteln behandelt sein; nicht mit Lebensmittel- oder Hautanwendungen vermischen.',
      'care':'Blüten dünn ausgebreitet schattig und luftig trocknen. Vor Licht und Feuchtigkeit schützen; Lebensmittelmaterial getrennt von Dekorationsware lagern.',
      'safety':'Viele beliebte Zierpflanzen sind giftig. Keine unbekannten Blüten essen, aufgießen oder räuchern. Pollen, Duftstoffe und Pflanzenschutzmittel können reizen oder Allergien auslösen.',
      'body':'Bestimmungsnotiz: Blütenaufbau, Blattstellung, Stängel, Frucht und Sorte fotografisch dokumentieren. Handelsname und botanische Art nicht gleichsetzen.',
    },
    'Gewürze und Küchenpflanzen': {
      'traditional_uses':'Gewürze werden traditionell vor allem kulinarisch, aromatisch und teilweise symbolisch eingesetzt. Küchengebrauch, konzentrierter Extrakt und ätherisches Öl sind unterschiedliche Zubereitungen.',
      'pairings':'Kulinarische Geschmackskombinationen sind keine Aussage über medizinische oder hautbezogene Verträglichkeit. Konzentrierte Öle und Extrakte nicht nach Küchenmengen dosieren.',
      'care':'Trocken, dunkel und luftdicht lagern. Ganze Gewürze behalten ihr Aroma meist länger als gemahlene; bei Feuchtigkeit, Schimmel oder Schädlingsbefall entsorgen.',
      'safety':'Allergien, mögliche Kreuzkontaminationen und die Risiken konzentrierter Gewürzöle beachten. Muskat, Zimtarten und andere Gewürze haben bei hoher Dosis eigene Risiken.',
      'body':'Materialnotiz: Küchenname, botanische Art, verwendeter Pflanzenteil, Herkunft, Verarbeitung und Lebensmittelqualität getrennt erfassen.',
    },
    'Früchte, Beeren und Samen': {
      'traditional_uses':'Früchte und Samen können Nahrungsmittel, Färbematerial oder symbolische Gaben sein. Essbarkeit ist art- und reifeabhängig; Kerne und Samen können andere Inhaltsstoffe als das Fruchtfleisch enthalten.',
      'pairings':'Keine unbekannten Beeren, Samen oder Kerne in Tees, Öle oder Spell Jars geben, die später geöffnet oder berührt werden. Allergene getrennt kennzeichnen.',
      'care':'Frisches Material zeitnah verarbeiten. Für trockene Lagerung vollständig trocknen und vor Feuchtigkeit, Schädlingen und Licht schützen.',
      'safety':'Verwechslungsgefahr bei Wildbeeren und Samen. Manche Samen und Kerne enthalten giftige Inhaltsstoffe; nicht probieren oder mahlen, solange die Art nicht sicher bestimmt ist.',
      'body':'Bestimmungsnotiz: Fruchtform, Samen, Reifezustand, Pflanze und Fundort dokumentieren. Fruchtfleisch und Kern getrennt betrachten.',
    },
    'Wurzeln und Rinden': {
      'traditional_uses':'Wurzeln und Rinden sind in Volksmedizin und Handwerk artspezifische Rohstoffe. Sammeln kann Pflanzen schädigen und ist nicht automatisch nachhaltig oder legal.',
      'pairings':'Nicht ohne fachliche Prüfung mit Tees, Tinkturen oder Ölen mischen. Rinden- und Wurzelpräparate können stärker konzentriert sein als Blatt- oder Blütenmaterial.',
      'care':'Nur sicher bestimmte und legal bezogene Ware verwenden. Vollständig trocknen, beschriften und trocken, dunkel sowie schädlingssicher lagern.',
      'safety':'Verwechslungs- und Überdosierungsrisiken beachten. Keine innere Anwendung aus allgemeinen Katalogangaben ableiten; Gegenanzeigen und Wechselwirkungen einzeln prüfen.',
      'body':'Bestimmungsnotiz: Herkunft, botanische Art, Alter, Pflanzenteil und Ernte-/Handelsform dokumentieren. Rinde und Wurzel nicht nur nach Farbe bestimmen.',
    },
    'Moose, Flechten und Pilze': {
      'traditional_uses':'Moose, Flechten und Pilze haben sehr unterschiedliche ökologische und volkskundliche Rollen. Eine traditionelle Nutzung ist keine Aussage über Essbarkeit oder Sicherheit.',
      'pairings':'Unbekannte Pilze, Flechten und Moose nicht in Tees, Öle, Räucherwerk oder Kosmetik einarbeiten. Materialien getrennt und eindeutig beschriftet halten.',
      'care':'Nur legal und nachhaltig gesammelte, sicher bestimmte Anschauungsobjekte trocken und getrennt lagern. Feuchte Proben können schimmeln.',
      'safety':'Pilzbestimmung ist anspruchsvoll; giftige Arten können tödlich sein. Keine Verzehrfreigabe aus Fotos oder Namen. Sporen und Schimmel nicht einatmen.',
      'body':'Bestimmungsnotiz: Sporenmerkmale, Fruchtkörper, Substrat, Wuchsform und Fundort durch fachkundige Bestimmung absichern.',
    },
    'Harze und Räucherstoffe': {
      'traditional_uses':'Harze werden historisch als Duftstoffe, Räucherstoffe, Lack- und Werkstoffrohstoffe genutzt. Herkunft, botanische Quelle und Handelsqualität sind nicht immer eindeutig; Duft und Symbolik sind keine medizinische Wirkung.',
      'pairings':'Harze einzeln auf Verträglichkeit und Brennverhalten prüfen. Keine unbekannten Harze, Kunstharze, lackierten Hölzer oder Duftöle auf Kohle geben.',
      'care':'Trocken, kühl, dunkel und dicht verschlossen lagern. Harze nach Herkunft und Handelsname beschriften; klebrige oder verunreinigte Ware getrennt halten.',
      'safety':'Rauch enthält Partikel und kann Atemwege reizen. Nur sehr kleine Mengen, hitzefeste Unterlage und gute Lüftung; bei Asthma, Schwangerschaft, Kindern oder Haustieren besser nicht verräuchern.',
      'body':'Materialnotiz: botanische Herkunft, Harztyp, Reinheit, Herkunftsland und nachhaltige/legal nachvollziehbare Beschaffung dokumentieren.',
    },
    'Räucherwerk & Räuchern': {
      'traditional_uses':'Räucherpraktiken sind regional, religiös und historisch verschieden. Moderne Deutungen als Reinigung oder Schutz sind persönliche bzw. zeitgenössische Symbolik und dürfen nicht als einheitliche alte Tradition ausgegeben werden.',
      'pairings':'Nur bekannte, ausdrücklich zum Räuchern geeignete Materialien mischen. Zuerst einzeln testen; keine unbekannten Pflanzen, Kunststoffe, lackierten Hölzer oder ätherischen Öle auf Kohle geben.',
      'care':'Räucherstoffe trocken und getrennt von Lebensmitteln lagern. Glutreste vollständig abkühlen lassen und sicher entsorgen.',
      'safety':'Rauchbelastung minimieren, kurz und gut belüftet räuchern, niemals unbeaufsichtigt. Rauch nicht direkt inhalieren; bei Atemwegsproblemen, Schwangerschaft, Kindern und Haustieren vermeiden.',
      'body':'Räuchernotiz: Material, Menge, Wärmequelle (Sieb/Kohle), Dauer, Lüftung und persönliche Reaktion dokumentieren.',
    },
    'Wasserarten': {
      'traditional_uses':'Wasserarten besitzen in Brauch und moderner Ritualpraxis symbolische Bedeutungen, die regional variieren. Mond- oder Sonnenwasser erhält dadurch keine nachgewiesenen besonderen Eigenschaften.',
      'pairings':'Wasser für symbolische Zwecke getrennt von Trink-, Kosmetik- und Pflanzenwasser halten. Keine Kräuter, Öle oder unbekannten Fundstoffe einlegen, wenn das Wasser später gelagert wird.',
      'care':'Sauberes Gefäß verwenden, Datum und Herkunft notieren, verschlossen und klar als nicht trinkbar kennzeichnen. Außenwasser zeitnah entsorgen.',
      'safety':'Unbehandeltes Regen-, Fluss-, Meer-, Schnee- und Sturmwasser nicht trinken und nicht auf Haut oder Wunden geben. Keime und Schadstoffe sind oft unsichtbar.',
      'body':'Wasserprotokoll: Herkunft, Sammelort, Datum, Wetter, Gefäß und Verwendungszweck dokumentieren. Symbolische Zuschreibungen als solche markieren.',
    },
    'Öle und Ölauszüge': {
      'traditional_uses':'Trägeröle, Mazerate, ätherische Öle und Duftmischungen sind verschiedene Produktarten. Ölauszüge dienen traditionell häufig der äußerlichen Pflege; eine selbst hergestellte Mischung ist kein Arzneimittel.',
      'pairings':'Nur vollständig trockene, sicher bestimmte Pflanzen in einfache Ölauszüge geben. Ätherische Öle benötigen eine separate, fachgerechte Verdünnungs- und Sicherheitsprüfung.',
      'care':'Kleine Mengen in sauberen, vollständig trockenen Gefäßen herstellen. Dunkel und kühl lagern; bei Schimmel, Gas, Trübung oder ranzigem Geruch entsorgen.',
      'safety':'Wasser in Öl begünstigt mikrobielles Wachstum. Frische Kräuter und Knoblauch nicht als ungekühlten Lebensmittelölauszug lagern. Allergien und Hautreizungen beachten; nicht einnehmen.',
      'body':'Ölnotiz: Trägeröl, Pflanzenteil, Trocknungszustand, Ansatzdatum, Filterung, Lagerung und beobachtete Veränderungen dokumentieren.',
    },
    'Nägel, Metall und Fundstücke': {
      'traditional_uses':'Eisenobjekte erscheinen regional in Schutz-, Schwellen- und Abwehrüberlieferungen. Die konkrete Bedeutung muss historisch und örtlich belegt werden; heutige Symbolik ist davon getrennt.',
      'pairings':'Metallfundstücke nur als geschlossene Anschauungs- oder Symbolobjekte aufbewahren. Nicht in Kerzen, Wasser, Lebensmittel, Hautprodukte oder Räucherwerk geben.',
      'care':'Trocken, separat, kindersicher und ohne unnötige Bearbeitung lagern. Fundort, Zustand und mögliche Beschichtung dokumentieren.',
      'safety':'Stich-, Schnitt-, Rost-, Altbeschichtungs- und Kontaminationsrisiken. Keine Grabbeigaben entnehmen, keine Friedhofsobjekte beschädigen und unbekannte Metalle nicht abschleifen.',
      'body':'Fundobjekt-Notiz: Maße, Material, Korrosion, Fundkontext, rechtliche Herkunft und Provenienz dokumentieren; Alter oder Herkunft nicht aus dem Aussehen ableiten.',
    },
    'Körperbezogene und sensible Materialien': {
      'traditional_uses':'Körperbezogene Materialien haben in verschiedenen historischen und modernen Praktiken symbolische Rollen. Für persönliche Rituale sind sichere Symbole wie rote Tinte, Faden, Papier oder ein Foto vorzuziehen.',
      'pairings':'Keine Körperflüssigkeiten oder biologischen Materialien in Spell Jars, Öle, Lebensmittel, Kosmetik oder Gegenstände geben, die andere berühren. Symbolische Ersatzmaterialien verwenden.',
      'care':'Biologisches Material nicht sammeln, trocknen oder aufbewahren. Persönliche Symbolobjekte sauber und getrennt lagern.',
      'safety':'Keine Selbstverletzung und keine Blutentnahme für Rituale. Blut und Speichel können Krankheitserreger übertragen; unbekannte biologische Fundstücke nicht berühren.',
      'body':'Sensible Materialkarte: Herkunft, Hygiene, sichere Symbolalternativen und rechtliche/ethische Grenzen dokumentieren. Keine Anleitung zur Gewinnung biologischer Stoffe.',
    },
    'Mineralien und Gesteine': {
      'traditional_uses':'Mineralien werden in modernen spirituellen Traditionen symbolisch zugeordnet. Diese Bedeutungen sind kulturelle bzw. persönliche Deutungen und keine nachgewiesenen medizinischen Wirkungen.',
      'pairings':'Kombinationen nach Härte, Löslichkeit, Licht- und Wasserempfindlichkeit sowie möglicher Zusammensetzung beurteilen. Nicht jedes Mineral verträgt Wasser, Salz, Sonne oder Hautkontakt.',
      'care':'Staubarm mit geeignetem, materialgerechtem Verfahren reinigen. Weiche, poröse, beschichtete oder wasserlösliche Minerale trocken und separat lagern.',
      'safety':'Unbekannte Minerale nicht schleifen, bohren, erhitzen oder als Edelsteinwasser verwenden. Staub kann Quarz, Asbestfasern oder toxische Metalle enthalten; Herkunft und Mineralart prüfen.',
      'body':'Mineralnotiz: Mineralart, chemische Zusammensetzung, Härte, Spaltbarkeit, Löslichkeit, Beschichtung und Herkunft dokumentieren.',
    },
    'Wachs, Salz, Erde und Naturmaterialien': {
      'traditional_uses':'Wachs, Salz, Erde und Fasern werden in Handwerk, Haushalt und Symbolpraxis verwendet. Herkunft und Materialqualität bestimmen die geeignete Nutzung.',
      'pairings':'Salz, Wasser, Metall und Naturfasern können sich gegenseitig verändern. Materialien vor Kombination auf Feuchte, Korrosion, Brennbarkeit und Verunreinigung prüfen.',
      'care':'Trocken und getrennt nach Material lagern. Wachs vor Hitze und Licht schützen; Erde und Sand nur in geschlossenen, beschrifteten Behältern aufbewahren.',
      'safety':'Unbekannte Erde, Asche und Sand können Schadstoffe oder Keime enthalten. Feinstaub nicht einatmen; Kerzenwachs nie unbeaufsichtigt erhitzen.',
      'body':'Materialnotiz: Herkunft, Zusammensetzung, Körnung, Feuchtigkeit, Brennbarkeit und mögliche Behandlung dokumentieren.',
    },
    'Insekten und Spinnentiere': {
      'traditional_uses':'Insekten besitzen je nach Art und Region unterschiedliche Symboliken. Keine pauschale Bedeutung behaupten; Artbestimmung und Schutzstatus gehen vor.',
      'pairings':'Keine lebenden Tiere töten oder in Mischungen geben. Naturfunde nur als trockene Anschauungsobjekte in geschlossenen Behältern nutzen.',
      'care':'Nur legal und unbehandelt gefundene, vollständig trockene Exemplare in geschlossenen Boxen mit Fundetikett aufbewahren.',
      'safety':'Geschützte Arten nicht sammeln. Unbekannte, parasitierte oder mit Insektiziden belastete Tiere nicht berühren oder verbrennen.',
      'body':'Naturfundnotiz: Art, Fundort, Datum, Zustand und Schutzstatus dokumentieren. Bestimmung durch Fachliteratur oder Fachstelle absichern.',
    },
    'Federn, Knochen und tierische Naturfunde': {
      'traditional_uses':'Federn, Knochen, Muscheln und Geweihabwürfe haben vielfältige folkloristische Symboliken. Bedeutung und Legalität sind artspezifisch und regional.',
      'pairings':'Nur legal erworbene oder gefundene, hygienisch sichere Anschauungsobjekte kombinieren. Keine unbekannten Knochen oder Federn in Tee, Öl, Kosmetik oder Räucherwerk geben.',
      'care':'Trocken, staubarm und geschlossen lagern; Herkunft und Funddatum beschriften. Bei Schädlingsbefall getrennt halten.',
      'safety':'Artenschutzrecht beachten; Federn und Teile geschützter Arten können nicht frei gesammelt werden. Unbekannte Knochen können Krankheitserreger oder Schadstoffe tragen.',
      'body':'Fundnotiz: Art, Herkunft, Fundort, Datum, Zustand und rechtliche Prüfung dokumentieren. Eine Feder oder ein Knochen allein erlaubt oft keine sichere Artbestimmung.',
    },
  };

  static const Map<String, List<Map<String, String>>> _categorySources = {
    'Kräuter und Wildpflanzen': [
      {'title':'Plants of the World Online','url':'https://powo.science.kew.org/'},
      {'title':'EMA – Herbal medicinal products','url':'https://www.ema.europa.eu/en/human-regulatory-overview/herbal-medicinal-products'},
    ],
    'Bäume und Sträucher': [
      {'title':'Plants of the World Online','url':'https://powo.science.kew.org/'},
      {'title':'Bundesamt für Naturschutz','url':'https://www.bfn.de/'},
    ],
    'Blüten, Blätter und Zierpflanzen': [
      {'title':'Plants of the World Online','url':'https://powo.science.kew.org/'},
      {'title':'BfR – Bundesinstitut für Risikobewertung','url':'https://www.bfr.bund.de/'},
    ],
    'Gewürze und Küchenpflanzen': [
      {'title':'EMA – Herbal medicinal products','url':'https://www.ema.europa.eu/en/human-regulatory-overview/herbal-medicinal-products'},
      {'title':'BfR – Bundesinstitut für Risikobewertung','url':'https://www.bfr.bund.de/'},
    ],
    'Früchte, Beeren und Samen': [
      {'title':'Plants of the World Online','url':'https://powo.science.kew.org/'},
      {'title':'BfR – Bundesinstitut für Risikobewertung','url':'https://www.bfr.bund.de/'},
    ],
    'Wurzeln und Rinden': [
      {'title':'EMA – Herbal medicinal products','url':'https://www.ema.europa.eu/en/human-regulatory-overview/herbal-medicinal-products'},
      {'title':'Plants of the World Online','url':'https://powo.science.kew.org/'},
    ],
    'Moose, Flechten und Pilze': [
      {'title':'Deutsche Gesellschaft für Mykologie','url':'https://www.dgfm-ev.de/'},
      {'title':'Bundesamt für Naturschutz','url':'https://www.bfn.de/'},
    ],
    'Harze und Räucherstoffe': [
      {'title':'Plants of the World Online','url':'https://powo.science.kew.org/'},
      {'title':'European Chemicals Agency','url':'https://echa.europa.eu/'},
    ],
    'Räucherwerk & Räuchern': [
      {'title':'Umweltbundesamt – Innenraumhygiene','url':'https://www.umweltbundesamt.de/themen/gesundheit/kommissionen-arbeitsgruppen/ausschuss-fuer-innenraumrichtwerte'},
      {'title':'National Center for Biotechnology Information','url':'https://pubmed.ncbi.nlm.nih.gov/'},
    ],
    'Wasserarten': [
      {'title':'Umweltbundesamt – Trinkwasser','url':'https://www.umweltbundesamt.de/themen/wasser/trinkwasser'},
      {'title':'WHO – Drinking-water','url':'https://www.who.int/health-topics/drinking-water'},
    ],
    'Öle und Ölauszüge': [
      {'title':'European Chemicals Agency','url':'https://echa.europa.eu/'},
      {'title':'BfR – Bundesinstitut für Risikobewertung','url':'https://www.bfr.bund.de/'},
    ],
    'Nägel, Metall und Fundstücke': [
      {'title':'Bundesanstalt für Materialforschung und -prüfung','url':'https://www.bam.de/'},
    ],
    'Körperbezogene und sensible Materialien': [
      {'title':'Robert Koch-Institut – Infektionsschutz','url':'https://www.rki.de/'},
    ],
    'Mineralien und Gesteine': [
      {'title':'Mindat – Mineral database','url':'https://www.mindat.org/'},
      {'title':'USGS – Mineral Resources','url':'https://www.usgs.gov/centers/national-minerals-information-center'},
    ],
    'Wachs, Salz, Erde und Naturmaterialien': [
      {'title':'European Chemicals Agency','url':'https://echa.europa.eu/'},
      {'title':'Umweltbundesamt','url':'https://www.umweltbundesamt.de/'},
    ],
    'Insekten und Spinnentiere': [
      {'title':'GBIF – Global Biodiversity Information Facility','url':'https://www.gbif.org/'},
      {'title':'Bundesamt für Naturschutz','url':'https://www.bfn.de/'},
    ],
    'Federn, Knochen und tierische Naturfunde': [
      {'title':'CITES – Species+','url':'https://speciesplus.net/'},
      {'title':'Bundesamt für Naturschutz','url':'https://www.bfn.de/'},
    ],
  };

  static Map<String, String> _guidanceFor(String group) =>
      _groupGuidance[group] ?? const <String, String>{};

  static Future<void> _attachCategorySources(
    DatabaseExecutor txn, int entryId, String group, String now,
    Map<String, int> sourceCache,
  ) async {
    final refs = _categorySources[group] ?? const <Map<String, String>>[];
    for (final reference in refs) {
      final url = reference['url']!;
      int? sourceId = sourceCache[url];
      if (sourceId == null) {
        final rows = await txn.query('sources', columns: ['id'],
            where: 'url = ?', whereArgs: [url], limit: 1);
        if (rows.isNotEmpty) {
          sourceId = rows.first['id'] as int;
        }
      }
      if (sourceId == null) {
        sourceId = await txn.insert('sources', {
          'title': reference['title']!,
          'source_type': 'Fachquelle / Orientierung',
          'url': url,
          'tradition': group,
          'notes': 'Kategorieweite Einstiegsquelle. Sie belegt nicht automatisch jede Aussage zu einem einzelnen Material. Einzelne Arten, Stoffe, Anwendungen und Risiken müssen in der Quelle gezielt geprüft werden.',
          'created': now,
          'updated': now,
        });
      }
      sourceCache[url] = sourceId;
      await txn.insert('source_links', {
        'source_id': sourceId,
        'target_type': 'entry',
        'target_id': entryId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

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
          columns: ['id', 'body', 'notes', 'category', 'tags', ...profile.value.keys],
          where: "kind = ? AND title = ? COLLATE NOCASE AND tags LIKE ?",
          whereArgs: ['Material', profile.key, '%Grundkatalog%'],
          limit: 1,
        );
        if (rows.isEmpty) continue;
        final row = rows.first;
        final group = (row['category'] as String?) ?? '';
        final guidance = _guidanceFor(group);
        final updates = <String, Object?>{};

        // Catalog rows are marked explicitly. Replace only exact machine-seeded
        // placeholder text or unchanged category boilerplate; never overwrite
        // a user's edited text, notes, or a separately created entry.
        final body = (row['body'] as String?) ?? '';
        final generatedBody = body.startsWith(
          'Offline-Grunddatensatz im Compendium-Naturarchiv.',
        );
        final curatedBody = profile.value['body'];
        if (generatedBody && curatedBody != null && curatedBody.trim().isNotEmpty) {
          updates['body'] = curatedBody;
        }

        final notes = (row['notes'] as String?) ?? '';
        final generatedNotes = notes ==
            'Vorinstallierter Katalogeintrag. Persönliche Beobachtungen '
            'und Ergänzungen bleiben erhalten. Bei Wildfunden vor Verwendung '
            'Art, Herkunft und mögliche Verwechslungen fachkundig prüfen.';
        if (generatedNotes) {
          updates['notes'] =
              'Vorinstalliertes Compendium-Wissensprofil. Persönliche '
              'Beobachtungen und Ergänzungen können jederzeit hinzugefügt werden. '
              'Fachliche Aussagen und symbolische Überlieferungen sind getrennt '
              'zu betrachten; Quellen stehen beim Eintrag.';
        }

        for (final field in profile.value.entries) {
          final current = row[field.key];
          final isEmpty = current == null || current.toString().trim().isEmpty;
          final isUnchangedBoilerplate =
              guidance.containsKey(field.key) &&
              current == guidance[field.key];
          if (isEmpty || isUnchangedBoilerplate) {
            updates[field.key] = field.value;
          }
        }
        if (updates.isNotEmpty) {
          updates['updated'] = now;
          await txn.update('entries', updates,
            where: 'id = ?', whereArgs: [row['id']]);
        }
      }

      // Fill category-level starter guidance only in still-empty fields.
      // User-authored content and detailed profile text are never overwritten.
      final sourceCache = <String, int>{};
      final catalogRows = await txn.query(
        'entries',
        columns: ['id', 'category', 'title', 'tags', 'traditional_uses', 'pairings', 'care', 'safety', 'body', 'sources'],
        where: "kind = ? AND tags LIKE ?",
        whereArgs: ['Material', '%Grundkatalog%'],
      );
      for (final row in catalogRows) {
        final group = (row['category'] as String?) ?? '';
        final guidance = _guidanceFor(group);
        final updates = <String, Object?>{};
        for (final field in guidance.entries) {
          final current = row[field.key];
          if (current == null || current.toString().trim().isEmpty) {
            updates[field.key] = field.value;
          }
        }
        final refs = _categorySources[group] ?? const <Map<String, String>>[];
        if ((row['sources'] as String? ?? '').trim().isEmpty && refs.isNotEmpty) {
          updates['sources'] = refs.map((ref) => '${ref['title']}: ${ref['url']}').join('\n');
        }
        if (updates.isNotEmpty) {
          updates['updated'] = now;
          await txn.update('entries', updates, where: 'id = ?', whereArgs: [row['id']]);
        }
        await _attachCategorySources(txn, row['id'] as int, group, now, sourceCache);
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

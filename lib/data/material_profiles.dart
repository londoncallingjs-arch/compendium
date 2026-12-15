/// Curated offline profiles for common Central European plants and materials.
/// Folk traditions must be kept separate from botanical and safety facts.
class MaterialProfiles {
  static final Map<String, Map<String, String>> entries = _complete({
    'Lavendel': {
      'botanical_name':'Lavandula angustifolia Mill.',
      'habitat':'Sonnige, warme, eher trockene Standorte; in Mitteleuropa meist kultiviert.',
      'parts_used':'Blüten; Blätter nur bei eindeutig bestimmter Art und passender Anwendung.',
      'properties':'Immergrüner Halbstrauch mit schmalen, graugrünen Blättern und violetten Blütenähren. Duftend.',
      'season':'Blüte meist Juni bis August; Erntezeit abhängig von Standort und Witterung.',
      'body':'Botanische Tafel: Halbstrauch mit verholzter Basis, gegenständigen schmalen Blättern und endständigen Scheinquirlen in Ähren. Die Einzelblüten sind zweilippig. Für eine Bestimmung auch Kelch, Blattbehaarung und Wuchsform betrachten. Trocknung luftig, schattig und vollständig trocken; lichtgeschützt lagern.',
      'traditional_uses':'Lavendelblüten werden traditionell für Duftsäckchen, Potpourri, Badezusätze und dekorative Kräutermischungen verwendet. In der Volkskunde wird Lavendel häufig mit Ruhe, Schutz und Reinheit verbunden; keine medizinische Wirkzusage.',
      'pairings':'Passt als Duft- und Gestaltungskombination häufig zu Rose, Rosmarin oder Zitronenmelisse. Für Speisen nur ausdrücklich als Lebensmittel geeignete Lavendelqualität und sparsame Mengen verwenden.',
      'care':'Blüten luftig und schattig vollständig trocknen. Trocken, dunkel und luftdicht lagern; Duft regelmäßig kontrollieren.',
      'safety':'Nicht mit anderen Lavendelarten oder Zierhybriden gleichsetzen. Ätherisches Öl ist konzentriert und kann reizen oder Allergien auslösen; nicht unverdünnt auftragen oder einnehmen.'
    },
    'Echte Kamille': {
      'botanical_name':'Matricaria chamomilla L. (Syn. Matricaria recutita L.)',
      'habitat':'Äcker, Wegränder und offene, nährstoffreiche Böden; auch kultiviert.',
      'parts_used':'Blütenköpfchen.',
      'properties':'Fein gefiederte Blätter; Blütenköpfchen mit weißen Zungenblüten und gelbem, später hohlem kegeligem Blütenboden.',
      'season':'Blüte meist Mai bis September.',
      'body':'Botanische Tafel: Aufrechter, verzweigter Stängel mit fein zwei- bis mehrfach fiederteiligen Blättern. Der gelbe Blütenboden ist innen hohl – ein wichtiges Unterscheidungsmerkmal. Blütenköpfchen trocken und luftig nachtrocknen und vor Feuchtigkeit schützen.',
      'traditional_uses':'Kamillenblüten werden traditionell als Tee, für Duftkissen und in kosmetischen Rezepturen verwendet. Traditionelle Nutzung ist kein Ersatz für medizinische Beratung oder eine gesicherte Behandlung.',
      'pairings':'In Kräutermischungen häufig mit Pfefferminze oder Melisse kombiniert. Bei Korbblütler-Allergie besonders vorsichtig sein; Mischungen nicht als automatisch verträglich ansehen.',
      'care':'Blütenköpfchen rasch, luftig und schattig trocknen; trocken und lichtgeschützt lagern.',
      'safety':'Verwechslung mit Hundskamille-Arten möglich. Korbblütler können allergische Reaktionen auslösen. Nur sicher bestimmte, unbelastete Pflanzen sammeln.'
    },
    'Ringelblume': {
      'botanical_name':'Calendula officinalis L.',
      'habitat':'Gärten, Beete und gelegentlich verwilderte Standorte; meist kultiviert.',
      'parts_used':'Blütenblätter bzw. ganze Blütenköpfe.',
      'properties':'Einjährige bis kurzlebige krautige Pflanze mit wechselständigen, weich behaarten Blättern und orangegelben Korbblüten.',
      'season':'Blüte meist Juni bis zum Frost.',
      'body':'Botanische Tafel: Verzweigter Stängel, wechselständige längliche Blätter und große Körbchen mit Zungen- und Röhrenblüten. Die auffälligen gekrümmten Früchte sind charakteristisch. Blütenköpfe bei trockenem Wetter ernten und dünn ausgebreitet trocknen.',
      'safety':'Zier- und Saatgut können unterschiedlich behandelt sein. Korbblütler-Allergien beachten; nicht mit ähnlich gefärbten Korbblütlern allein anhand der Blütenfarbe bestimmen.'
    },
    'Rosmarin': {
      'botanical_name':'Salvia rosmarinus Spenn. (Syn. Rosmarinus officinalis L.)',
      'habitat':'Mediterrane, sonnige und trockene Standorte; in Mitteleuropa meist kultiviert.',
      'parts_used':'Blätter und junge Triebspitzen.',
      'properties':'Immergrüner, aromatischer Strauch; nadelartige Blätter mit eingerolltem Rand und heller Blattunterseite.',
      'season':'Blätter ganzjährig an frostfreien Pflanzen; Blüte meist Frühjahr bis Frühsommer.',
      'body':'Botanische Tafel: Verholzter Strauch mit gegenständigen, schmal-linealischen Blättern. Oberseite dunkelgrün, Unterseite filzig-hell. Kleine zweilippige Blüten sitzen in blattachselständigen Gruppen. Triebe luftig trocknen und trocken, dunkel lagern.',
      'traditional_uses':'Rosmarin dient als Küchenkraut, Duft- und Dekorationspflanze. In europäischen Volksbräuchen ist er regional mit Erinnerung, Treue und Schutz verbunden; Bedeutungen unterscheiden sich.',
      'pairings':'Kulinarisch häufig mit Thymian, Salbei, Knoblauch und Zitrusschalen kombiniert. Ätherisches Rosmarinöl ist nicht mit dem Küchenkraut gleichzusetzen.',
      'care':'Zweige luftig und schattig trocknen oder frisch kühl lagern. Getrocknete Blätter trocken, dunkel und luftdicht aufbewahren.',
      'safety':'Ätherisches Rosmarinöl ist hoch konzentriert und nicht mit dem Küchenkraut gleichzusetzen. Bei empfindlicher Haut und in Schwangerschaft oder bei bestimmten Erkrankungen medizinische Rücksprache halten.'
    },
    'Echter Salbei': {
      'botanical_name':'Salvia officinalis L.',
      'habitat':'Sonnige, trockene, durchlässige Standorte; in Mitteleuropa häufig kultiviert.',
      'parts_used':'Blätter.',
      'properties':'Verholzender Halbstrauch mit gegenständigen, graugrünen, runzeligen und aromatischen Blättern.',
      'season':'Blüte meist Mai bis Juli; Blätter vor oder während der Blüte sammeln.',
      'body':'Botanische Tafel: Vierkantiger Stängel, kreuzgegenständige Blätter mit fein gekerbtem Rand und filziger Oberfläche. Lippenblüten stehen in Scheinquirlen. Blätter einzeln und luftig trocknen.',
      'traditional_uses':'Salbei wird traditionell als Gewürz, Duftkraut und in regionalen Bräuchen verwendet. Rauch- und Heiltraditionen sind kulturell unterschiedlich und nicht mit einer medizinischen Wirksamkeit gleichzusetzen.',
      'pairings':'Kulinarisch häufig mit Rosmarin, Thymian und kräftigen Speisen kombiniert. Wegen des natürlichen Thujongehalts keine hoch dosierten Eigenanwendungen aus dem Eintrag ableiten.',
      'care':'Blätter luftig und schattig trocknen. Trocken und lichtgeschützt lagern; ätherisches Öl getrennt und kindersicher aufbewahren.',
      'safety':'Salbei enthält je nach Chemotyp Thujon. Ätherisches Öl nicht eigenständig innerlich anwenden; hohe Mengen und längere Anwendung können problematisch sein.'
    },
    'Pfefferminze': {
      'botanical_name':'Mentha × piperita L.',
      'habitat':'Feuchte, nährstoffreiche Böden; meist kultiviert, gelegentlich verwildert.',
      'parts_used':'Blätter und blühende Triebspitzen.',
      'properties':'Aromatische Staude mit vierkantigem Stängel, gegenständigen gesägten Blättern und meist violetten Blüten.',
      'season':'Blüte meist Juli bis September; Blätter vor oder zu Blühbeginn.',
      'body':'Botanische Tafel: Kreuzgegenständige Blätter, deutlich gesägter Rand und vierkantiger Stängel. Die Art ist eine Kulturhybride; Ausläuferbildung ist typisch. Blätter rasch und schattig trocknen.',
      'traditional_uses':'Pfefferminze wird traditionell als Küchen- und Teekraut sowie für Duftmischungen verwendet. In moderner Symbolik wird sie teils mit Frische und Klarheit verbunden; keine Heilwirkung zuschreiben.',
      'pairings':'Häufige Küchen-Kombinationen sind Zitronenmelisse, Kakao, Zitrusnoten und andere Minzen. Ätherisches Pfefferminzöl ist deutlich konzentrierter als das Kraut.',
      'care':'Blätter rasch, schattig und luftig trocknen. Vor Licht und Feuchtigkeit geschützt lagern.',
      'safety':'Minzen sind untereinander leicht zu verwechseln. Pfefferminzöl kann Schleimhäute reizen und ist für Säuglinge und Kleinkinder im Gesichtsbereich ungeeignet.'
    },
    'Zitronenmelisse': {
      'botanical_name':'Melissa officinalis L.',
      'habitat':'Gärten, lichte Säume und nährstoffreiche Böden.',
      'parts_used':'Blätter und junge Triebspitzen.',
      'properties':'Staude aus der Lippenblütlerfamilie; gegenständige, gekerbte Blätter mit zitronigem Duft beim Zerreiben.',
      'season':'Blüte meist Juni bis August; Blätter vor der Blüte besonders aromatisch.',
      'body':'Botanische Tafel: Vierkantiger Stängel, kreuzgegenständige herz-eiförmige Blätter und kleine helle Lippenblüten in Blattachseln. Blätter vorsichtig schattig trocknen, da sie leicht nachdunkeln.',
      'traditional_uses':'Melissenblätter werden traditionell als Küchen- und Teekraut sowie für Duftkissen und Kräutermischungen verwendet. Volkskundliche Zuordnungen betonen häufig Freundlichkeit und Ausgleich; keine medizinische Wirkzusage.',
      'pairings':'Passt kulinarisch häufig zu Pfefferminze, Lavendel, Zitronenschale und milden Blütenkräutern. Individuelle Verträglichkeit bleibt davon unabhängig.',
      'care':'Blätter möglichst rasch und schattig trocknen. In luftdichten, lichtgeschützten Behältern lagern.',
      'safety':'Nicht allein nach Zitronenduft bestimmen. Bei Lippenblütler-Allergie vorsichtig sein; für konzentrierte Extrakte gelten andere Risiken als für die Pflanze.'
    },
    'Brennnessel': {
      'botanical_name':'Urtica dioica L.',
      'habitat':'Stickstoffreiche Böden, Ufer, Säume und lichte Wälder.',
      'parts_used':'Junge Blätter; Fasern aus Stängeln als traditionelles Pflanzenmaterial.',
      'properties':'Ausdauernde zweihäusige Staude mit gegenständigen gesägten Blättern und Brennhaaren.',
      'season':'Junge Triebe im Frühjahr; Blüte meist Juni bis Oktober.',
      'body':'Botanische Tafel: Vierkantiger Stängel, gegenständige zugespitzte Blätter und getrennte männliche bzw. weibliche Blütenstände. Brennhaare sind an Stängel und Blättern sichtbar. Pflanzen nur mit Handschuhen handhaben.',
      'safety':'Brennhaare verursachen Hautreaktionen. Nicht an Straßen, Hundestrecken oder belasteten Flächen sammeln. Verwechslungen mit Taubnesseln sind möglich; diese besitzen keine Brennhaare.'
    },
    'Löwenzahn': {
      'botanical_name':'Taraxacum officinale agg.',
      'habitat':'Wiesen, Rasen, Wegränder und nährstoffreiche Böden.',
      'parts_used':'Blätter, Blüten und Wurzeln – jeweils abhängig von Zweck und sicherer Bestimmung.',
      'properties':'Grundständige Blattrosette, hohler blattloser Blütenstängel und gelber Korb; alle Pflanzenteile führen Milchsaft.',
      'season':'Blüte meist März bis Oktober; Wurzeln im Herbst oder zeitigen Frühjahr.',
      'body':'Botanische Tafel: Rosette mit unterschiedlich tief eingeschnittenen Blättern; jeder blattlose Stängel trägt ein einzelnes Körbchen. Nach der Blüte entsteht eine kugelige Pusteblume aus Flugfrüchten. Wurzeln gründlich reinigen und nur vollständig trocken lagern.',
      'safety':'Taraxacum ist eine formenreiche Sammelgruppe. Milchsaft kann bei empfindlichen Personen Hautreaktionen auslösen. Nicht mit anderen gelb blühenden Korbblütlern allein anhand der Blütenfarbe verwechseln.'
    },
    'Schafgarbe': {
      'botanical_name':'Achillea millefolium L. agg.',
      'habitat':'Wiesen, Wegränder und trockene bis frische offene Standorte.',
      'parts_used':'Blühende oberirdische Triebteile.',
      'properties':'Fein mehrfach gefiederte, aromatische Blätter; zahlreiche kleine Körbchen in flachen Blütenständen.',
      'season':'Blüte meist Juni bis Oktober.',
      'body':'Botanische Tafel: Aufrechter Stängel mit wechselständigen, fein zerteilten Blättern. Viele kleine Körbchen bilden eine flache bis leicht gewölbte Trugdolde. Blühende Triebe luftig und schattig trocknen.',
      'safety':'Artengruppe mit ähnlichen Doldenblütlern und Korbblütlern im Umfeld. Nicht ohne sichere Bestimmung sammeln. Kann bei Korbblütler-Allergie Reaktionen auslösen.'
    },
    'Thymian': {
      'botanical_name':'Thymus vulgaris L.',
      'habitat':'Sonnige, trockene, steinige Standorte; in Mitteleuropa meist kultiviert.',
      'parts_used':'Blätter und blühende Triebspitzen.',
      'properties':'Niedriger, verholzender Halbstrauch mit kleinen gegenständigen Blättern und rosa bis violetten Lippenblüten.',
      'season':'Blüte meist Mai bis Oktober.',
      'body':'Botanische Tafel: Kleine elliptische Blätter an kurzen Seitentrieben; Stängel an der Basis verholzt. Blüten stehen in Scheinquirlen. Triebe in kleinen Bündeln kopfüber an einem luftigen, schattigen Ort trocknen.',
      'safety':'Thymianarten und -sorten unterscheiden sich im Gehalt ätherischer Öle. Konzentriertes Thymianöl kann Haut und Schleimhäute reizen.'
    },
    'Spitzwegerich': {
      'botanical_name':'Plantago lanceolata L.',
      'habitat':'Wiesen, Wegränder und kurzrasige Standorte.',
      'parts_used':'Blätter und Blütenstände.',
      'properties':'Grundständige schmale Blätter mit meist fünf deutlich parallelen Längsnerven; blattlose Blütenstängel mit brauner Ähre.',
      'season':'Blüte meist April bis September.',
      'body':'Botanische Tafel: Blattrosette mit lanzettlichen, ganzrandigen Blättern. Die Blütenähre sitzt auf einem langen, blattlosen Stängel und zeigt auffällige helle Staubfäden. Blätter einzeln und rasch trocknen.',
      'safety':'Nicht mit Breitwegerich verwechseln; beide sind unterschiedliche Arten. Nur saubere, nicht von Tieren verunreinigte Blätter sammeln.'
    },
    'Gänseblümchen': {
      'botanical_name':'Bellis perennis L.',
      'habitat':'Rasen, Wiesen und häufig gemähte Grünflächen.',
      'parts_used':'Blütenköpfchen und junge Blätter.',
      'properties':'Kleine grundständige Rosette; einzelne Blütenköpfchen mit weißen bis rosafarbenen Zungenblüten und gelber Mitte.',
      'season':'Blüte nahezu ganzjährig, Schwerpunkt Frühjahr bis Herbst.',
      'body':'Botanische Tafel: Spatelige, am Grund rosettig angeordnete Blätter. Jeder blattlose Stängel trägt ein einzelnes Körbchen. Die Zungenblüten können außen rötlich überlaufen sein.',
      'safety':'Nicht auf intensiv behandelten Rasenflächen oder stark frequentierten Hundewiesen sammeln. Korbblütler-Allergien beachten.'
    },
    'Bärlauch': {
      'botanical_name':'Allium ursinum L.',
      'habitat':'Feuchte, nährstoffreiche Laubwälder und schattige Auen.',
      'parts_used':'Blätter; Zwiebeln nur unter Beachtung des Naturschutzes.',
      'properties':'Zwei bis drei grundständige, weichere Blätter mit charakteristischem Knoblauchgeruch; weiße sternförmige Blüten in einer Scheindolde.',
      'season':'Blätter meist März bis Mai; Blüte April bis Juni.',
      'body':'Botanische Tafel: Jedes Blatt entspringt einzeln an einem eigenen Blattstiel aus der Zwiebel. Die Blattunterseite ist matt; Blüten stehen in einer lockeren weißen Dolde. Geruch allein ist kein ausreichendes Bestimmungsmerkmal.',
      'safety':'Lebensgefährliche Verwechslung möglich, besonders mit Maiglöckchen und Herbstzeitlose. Jedes einzelne Blatt sicher bestimmen; niemals ganze Büschel blind pflücken. Bei Unsicherheit nicht sammeln.'
    },
    'Waldmeister': {
      'botanical_name':'Galium odoratum (L.) Scop.',
      'habitat':'Schattige, frische bis feuchte Laubwälder.',
      'parts_used':'Oberirdische Pflanzenteile, traditionell vor allem vor der Blüte.',
      'properties':'Quirlständige schmale Blätter und kleine weiße vierzählige Blüten; charakteristischer Duft entsteht beim Welken.',
      'season':'Blüte meist April bis Juni.',
      'body':'Botanische Tafel: Vierkantiger Stängel mit scheinbar sternförmig angeordneten Blattquirlen. Kleine weiße Blüten stehen in lockeren Blütenständen. Pflanzenteile dünn auslegen und kontrolliert welken bzw. trocknen.',
      'safety':'Enthält Cumarin; größere Mengen können gesundheitsschädlich sein. Nicht für hoch dosierte oder regelmäßige innere Anwendung verwenden.'
    },
    'Echtes Johanniskraut': {
      'botanical_name':'Hypericum perforatum L.',
      'habitat':'Sonnige Säume, Böschungen, Wiesen und lichte Gebüsche.',
      'parts_used':'Blühende Triebspitzen.',
      'properties':'Gegenständige Blätter mit durchscheinenden Öldrüsen; gelbe Blüten mit zahlreichen Staubblättern, Blütenblätter oft schwarz punktiert.',
      'season':'Blüte meist Juni bis September.',
      'body':'Botanische Tafel: Aufrechter Stängel mit zwei Längskanten, gegenständigen ovalen Blättern und gelben fünfzähligen Blüten. Gegen das Licht erscheinen Blattdrüsen punktiert. Blühende Triebe locker und schattig trocknen.',
      'safety':'Kann die Lichtempfindlichkeit erhöhen und zahlreiche Arzneimittel-Wechselwirkungen verursachen. Nicht eigenständig als Arznei anwenden; sichere Artbestimmung ist wichtig.'
    },
    'Wermut': {
      'botanical_name':'Artemisia absinthium L.',
      'habitat':'Trockene, sonnige Ruderalstellen und steinige Böden.',
      'parts_used':'Blätter und blühende Triebspitzen als botanisches Anschauungsmaterial.',
      'properties':'Silbrig-graue, stark aromatische, tief geteilte Blätter; kleine gelbliche Körbchen.',
      'season':'Blüte meist Juli bis September.',
      'body':'Botanische Tafel: Aufrechter, verzweigter Halbstrauch mit silbrig behaarten Blättern. Die kleinen kugeligen Körbchen hängen in rispigen Blütenständen. Blattoberfläche und Behaarung sind wichtige Merkmale.',
      'safety':'Enthält je nach Herkunft Thujon und weitere intensive Inhaltsstoffe. Nicht zur Selbstmedikation oder inneren Anwendung empfehlen; ätherisches Öl meiden.'
    },
    'Beifuß': {
      'botanical_name':'Artemisia vulgaris L.',
      'habitat':'Wegränder, Ufer, Brachen und nährstoffreiche Ruderalflächen.',
      'parts_used':'Blätter und Blütenstände als Anschauungs- und Duftmaterial.',
      'properties':'Oberseits dunkelgrüne, unterseits meist weißfilzige, fiederteilige Blätter; rispige Blütenstände mit kleinen Körbchen.',
      'season':'Blüte meist Juli bis September.',
      'body':'Botanische Tafel: Hoher, oft rötlich überlaufener Stängel. Die Blattunterseite ist heller bis weißfilzig; Blütenkörbchen sind klein und unscheinbar. Blätter getrennt von anderen Artemisia-Arten dokumentieren.',
      'safety':'Pollen können starke Allergien auslösen. Nicht mit Ambrosia oder anderen Artemisia-Arten verwechseln; bei Korbblütler-Allergie Vorsicht.'
    },
    'Holunderblüten': {
      'botanical_name':'Sambucus nigra L.',
      'habitat':'Hecken, Waldränder, Gärten und nährstoffreiche Standorte.',
      'parts_used':'Blütenstände; Beeren sind ein eigener Materialeintrag.',
      'properties':'Flache bis leicht gewölbte Schirmrispen mit vielen kleinen cremeweißen Blüten; gefiederte Blätter.',
      'season':'Blüte meist Mai bis Juli.',
      'body':'Botanische Tafel: Strauch mit gegenständigen unpaarig gefiederten Blättern. Blütenstände sind breit und flach. Ganze Blütenstände bei trockenem Wetter schneiden und luftig trocknen.',
      'safety':'Nicht mit Zwergholunder oder anderen Dolden-/Schirmblütlern verwechseln. Pflanzenteile außerhalb der reifen, korrekt verarbeiteten Beeren können problematische Inhaltsstoffe enthalten.'
    },
    'Birke': {
      'botanical_name':'Betula pendula Roth',
      'habitat':'Lichte Wälder, Heiden, Brachen und sandige Böden.',
      'parts_used':'Blätter, Rinde und Kätzchen als getrennt zu dokumentierende Materialien.',
      'properties':'Weiße, oft abblätternde Rinde; dreieckig-rhombische gesägte Blätter; hängende weibliche und männliche Kätzchen.',
      'season':'Blattaustrieb April bis Mai; Kätzchen je nach Geschlecht und Entwicklungsphase im Frühjahr.',
      'body':'Botanische Tafel: Schlanker Stamm mit heller Rinde und dunklen Rindenrissen. Junge Zweige oft fein warzig; Blätter dreieckig und doppelt gesägt. Rinde nicht ringeln oder lebende Bäume schädigen.',
      'safety':'Birkenpollen sind häufige Allergieauslöser. Rinde nur von legalen, bereits abgefallenen oder fachgerecht bereitgestellten Stücken nutzen.'
    },
    'Stieleiche': {
      'botanical_name':'Quercus robur L.',
      'habitat':'Laubwälder, Parks und nährstoffreiche Böden.',
      'parts_used':'Blätter, Eicheln und abgefallene Zweige; Rinde nur als Fundmaterial.',
      'properties':'Gelappte Blätter mit typischen Öhrchen am Blattgrund; Eicheln sitzen an langen Stielen.',
      'season':'Blüte April bis Mai; Eicheln reifen im Herbst.',
      'body':'Botanische Tafel: Blatt mit rundlichen Lappen und deutlich geöhrtem Blattgrund. Die Eichel sitzt charakteristisch an einem langen Fruchtstiel. Abgefallene Blätter und Früchte getrennt dokumentieren.',
      'safety':'Eicheln enthalten Gerbstoffe und sind roh nicht als Lebensmittel geeignet. Nicht mit anderen Eichenarten verwechseln, wenn genaue Artangabe wichtig ist.'
    },
    'Hagebutte': {
      'botanical_name':'Rosa canina L. Artengruppe',
      'habitat':'Hecken, Waldränder, Böschungen und sonnige Gebüsche.',
      'parts_used':'Scheinfrüchte; Blütenblätter als separates Material.',
      'properties':'Rote bis orange Sammelnussfrucht mit zahlreichen borstigen Nüsschen im Inneren; Sträucher mit Stacheln und gefiederten Blättern.',
      'season':'Blüte Mai bis Juli; Früchte meist ab Spätsommer bis Winter.',
      'body':'Botanische Tafel: Die rote Hagebutte ist eine Scheinfrucht; im Inneren sitzen zahlreiche kleine Nüsschen und feine reizende Härchen. Früchte reif ernten, Kelchreste entfernen und bei Verarbeitung Kerne und Härchen sorgfältig aussieben.',
      'safety':'Die feinen Härchen können Haut und Schleimhäute reizen. Nur sicher bestimmte, unbelastete Früchte sammeln.'
    },
    'Holunderbeere': {
      'botanical_name':'Sambucus nigra L.',
      'habitat':'Hecken, Waldränder, Gärten und nährstoffreiche Standorte.',
      'parts_used':'Reife Früchte; Blüten separat erfassen.',
      'properties':'Kleine dunkelviolette bis schwarze Steinfrüchte in hängenden Fruchtständen.',
      'season':'Reife meist August bis Oktober.',
      'body':'Botanische Tafel: Gegenständige gefiederte Blätter, flache Blütenrispen und später hängende Fruchtstände. Reife Früchte sind dunkel gefärbt. Fruchtstände getrennt von Blättern und Stielen dokumentieren.',
      'safety':'Unreife Früchte sowie Blätter, Rinde und rohe Pflanzenteile können Übelkeit und andere Beschwerden auslösen. Nicht roh verzehren; nur korrekt identifizierte, vollständig reife und sachgerecht erhitzte Früchte verwenden.'
    },
    'Isländisches Moos': {
      'botanical_name':'Cetraria islandica (L.) Ach.',
      'habitat':'Heiden, lichte Wälder und nährstoffarme, saubere Standorte.',
      'parts_used':'Der gesamte Flechtenkörper (Thallus).',
      'properties':'Flechte, kein echtes Moos; aufrechter, bandartig verzweigter, braun-oliv bis graugrüner Thallus.',
      'season':'Ganzjährig sichtbar; Sammlung nur dort, wo rechtlich zulässig und ökologisch vertretbar.',
      'body':'Botanische Tafel: Blattloser, geweihartig verzweigter Flechtenkörper mit abgeflachten Lappen und hellerer Unterseite. Flechten wachsen langsam und reagieren empfindlich auf Luftbelastung. Fundort und Substrat dokumentieren.',
      'safety':'Flechten sind keine Moose. Nicht in Schutzgebieten sammeln; Verwechslungen mit anderen Flechten sind möglich. Staub und Umweltbelastungen beachten.'
    },
    'Weihrauch': {
      'botanical_name':'Boswellia spp.',
      'habitat':'Trockene Regionen Nordostafrikas und der Arabischen Halbinsel; Handelsware meist aus Anbau oder Wildsammlung.',
      'parts_used':'Getrocknetes Stamm- und Astharz.',
      'properties':'Aromatisches Harz in hellen bis bernsteinfarbenen Körnern oder Stücken; botanische Art ist anhand des Harzes allein oft nicht sicher bestimmbar.',
      'season':'Handelsware ganzjährig; Herkunft und Erntezeit variieren.',
      'body':'Materialtafel: Harzstücke mit unregelmäßiger Oberfläche und variierenden Farbnuancen. Für eine belastbare Zuordnung sind Herkunft, Handelsbezeichnung und Lieferantendokumentation nötig.',
      'traditional_uses':'Weihrauchharz wird in unterschiedlichen religiösen und regionalen Traditionen als Räucherstoff bei Zeremonien, Gebet und zur Beduftung von Räumen verwendet. In modernen spirituellen Deutungen wird es oft mit Reinigung, Andacht und Sammlung verbunden. Das sind kulturelle bzw. symbolische Zuordnungen, keine nachgewiesenen Wirkungen auf Gesundheit oder Ereignisse.',
      'pairings':'In modernen Räuchermischungen wird Weihrauch häufig mit Myrrhe, Benzoe oder holzigen Räucherstoffen kombiniert. Das ist keine universelle historische Rezeptur. Erst kleine Einzelmengen getrennt testen; unbekannte Harze und Kräuter nicht blind mischen. Für Mischungen nur eindeutig deklarierte Räucherqualität verwenden.',
      'care':'Trocken, kühl, dunkel und gut verschlossen lagern. Vor Feuchtigkeit und direkter Sonne schützen; Harzsorten und Herkunft getrennt beschriften.',
      'charging':'Ein Harz wird nicht wie ein Kristall aufgeladen oder entladen. Wenn du eine symbolische Widmung möchtest, formuliere sie als persönliche Intention; dafür ist keine zusätzliche Erhitzung nötig.',
      'wearing':'Nicht direkt auf die Haut auftragen, nicht als Kosmetik oder Schmuckharz verwenden und nicht einnehmen. Als Räucherstoff nur auf geeigneter hitzefester Unterlage bzw. geeignetem Räuchergerät nutzen.',
      'safety':'Rauch kann Atemwege reizen und Feinstaub freisetzen. Nur sparsam, gut belüftet und mit Abstand zu Brennbarem verwenden. Glut nie unbeaufsichtigt lassen; Kinder, Haustiere und empfindliche Personen vor Rauch schützen. Nicht einnehmen.'
    },
    'Myrrhe': {
      'botanical_name':'Commiphora spp.',
      'habitat':'Trockene Regionen Afrikas und der Arabischen Halbinsel.',
      'parts_used':'Getrocknetes Stammharz.',
      'properties':'Rötlichbraunes bis dunkelbraunes, aromatisches Harz; botanische Art meist nicht am Harzstück allein bestimmbar.',
      'season':'Handelsware ganzjährig; Herkunft und Ernte variieren.',
      'body':'Materialtafel: Unregelmäßige Harzstücke, oft mit mattem Bruch und harzigem Duft. Handelsqualität und Artzuordnung anhand der Lieferantendaten dokumentieren.',
      'traditional_uses':'Myrrhe wird seit langer Zeit als aromatisches Räucherharz und in unterschiedlichen historischen Salb- und Dufttraditionen erwähnt. In modernen spirituellen Deutungen wird sie häufig mit Abschied, Erinnerung, Schutz oder Vertiefung verbunden. Bedeutungen unterscheiden sich nach Kultur und Epoche; daraus folgt keine medizinische Wirkung.',
      'pairings':'In modernen Räuchermischungen wird Myrrhe häufig mit Weihrauch, Benzoe oder holzigen Duftstoffen kombiniert. Mischungsverhältnisse sind Geschmackssache und nicht traditionsübergreifend festgelegt. Mit sehr kleinen Mengen beginnen und nur Räucherware bekannter Herkunft verwenden.',
      'care':'Trocken, dunkel und luftdicht lagern; vor Wärme und Feuchtigkeit schützen. Harzsorten getrennt aufbewahren und eindeutig beschriften.',
      'charging':'Myrrhe ist ein Räucherharz und kein Kristall. Eine symbolische Widmung kann über eine persönliche Intention erfolgen; kein zusätzliches Erhitzen zum „Aufladen“ erforderlich.',
      'wearing':'Nicht unverdünnt auf die Haut geben, nicht einnehmen und nicht als selbst hergestelltes Körperprodukt verwenden. Für Räucherzwecke nur in geeigneter, hitzefester Ausstattung verwenden.',
      'safety':'Rauch kann Atemwege reizen. Nur sparsam und gut belüftet räuchern; Glut nie unbeaufsichtigt lassen. Nicht einnehmen und nicht auf offene Hautstellen auftragen. Bei Unsicherheit zu medizinischer Anwendung keine Selbstbehandlung mit Harzpräparaten.'
    },
    'Bienenwachs': {
      'botanical_name':'Apis mellifera – Wachsprodukt der Honigbiene',
      'habitat':'Im Bienenstock von Arbeiterinnen gebildet; Herkunft aus Imkerei oder Handel.',
      'parts_used':'Gereinigtes Wachs.',
      'properties':'Festes, je nach Reinigung gelbes bis weißes Wachs mit charakteristischem mildem Geruch; schmilzt bei moderater Erwärmung.',
      'season':'Ganzjährig erhältlich; Gewinnung abhängig von Imkereipraxis.',
      'body':'Materialtafel: Wachs ist ein tierisches Naturprodukt, keine Pflanze. Farbe und Geruch variieren mit Herkunft und Reinigung. Kühl, trocken und vor Staub geschützt lagern.',
      'safety':'Nicht unbeaufsichtigt erhitzen; heißes Wachs kann schwere Verbrennungen verursachen und überhitztes Wachs kann sich entzünden. Kerzen nie ohne Aufsicht brennen lassen.'
    },
    'Ceylon-Zimt': {
      'botanical_name':'Cinnamomum verum J.Presl',
      'habitat':'Tropischer immergrüner Baum; Gewürzhandel überwiegend aus kultivierten Beständen.',
      'parts_used':'Getrocknete innere Rinde.',
      'properties':'Aromatische, dünne Rindenschichten; mild-süßliches Aroma. Ceylon-Zimt von Cassia-Zimt unterscheiden.',
      'season':'Handelsware ganzjährig; Herkunft und Kennzeichnung prüfen.',
      'body':'Materialtafel: Gewürzrinde mit dünnen, papierartigen Schichten. Botanische Herkunft und Handelsqualität anhand der Produktangaben dokumentieren.',
      'traditional_uses':'Ceylon-Zimt wird vor allem als Küchengewürz, in Gebäck, Getränken und Duftmischungen verwendet. Historische und symbolische Zuordnungen sind regional verschieden.',
      'pairings':'Kulinarisch häufig mit Ingwer, Kardamom, Nelke, Apfel und Kakao kombiniert. Bei Gewürzmischungen die Mengen sparsam abstimmen.',
      'care':'Trocken, kühl, dunkel und luftdicht lagern. Vor Feuchtigkeit und Fremdgerüchen schützen.',
      'safety':'Gewürz nicht mit konzentriertem Zimtöl verwechseln. Keine hoch dosierte oder medizinische Anwendung aus kulinarischen Rezepten ableiten.'
    },
    'Gewürznelke': {
      'botanical_name':'Syzygium aromaticum (L.) Merr. & L.M.Perry',
      'habitat':'Tropischer immergrüner Baum; Gewürznelken sind getrocknete Blütenknospen.',
      'parts_used':'Getrocknete, ungeöffnete Blütenknospen.',
      'properties':'Dunkelbraune, stark aromatische Knospen mit charakteristischer Nagelform.',
      'season':'Handelsware ganzjährig; Herkunft und Qualität variieren.',
      'body':'Materialtafel: Die Gewürznelke ist eine Blütenknospe, keine Rinde oder Frucht. Kopf und Stiel sind gut erkennbar.',
      'traditional_uses':'Nelken werden als Küchengewürz, in Duftpotpourris und traditionellen Wintermischungen verwendet. Volkskundliche Bedeutungen sind nicht einheitlich.',
      'pairings':'Kulinarisch häufig mit Zimt, Sternanis, Kardamom, Orange und Apfel kombiniert. Wegen des intensiven Aromas sparsam dosieren.',
      'care':'Ganz und luftdicht, trocken und dunkel lagern. Gemahlene Nelken verlieren schneller Aroma.',
      'safety':'Nelkenöl ist hoch konzentriert und kann reizen. Das Gewürz nicht mit ätherischem Öl gleichsetzen oder hoch dosiert innerlich anwenden.'
    },
    'Ingwer': {
      'botanical_name':'Zingiber officinale Roscoe',
      'habitat':'Tropische Staude; das Gewürz stammt aus dem unterirdischen Rhizom.',
      'parts_used':'Frisches oder getrocknetes Rhizom.',
      'properties':'Knotiges, aromatisches Rhizom mit würzig-scharfem Geschmack; oberirdische Pflanzenteile sind grasartig.',
      'season':'Erntezeit abhängig von Anbau und Reife; Handelsware ganzjährig.',
      'body':'Botanische Tafel: Verwendet wird das Rhizom, kein Wurzelgeflecht. Schnittflächen und Verzweigungen dokumentieren.',
      'traditional_uses':'Ingwer wird traditionell als Küchengewürz, in Getränken und in regionalen Hausmitteltraditionen verwendet. Daraus folgt keine gesicherte medizinische Wirkung.',
      'pairings':'Kulinarisch häufig mit Zimt, Kardamom, Nelke, Kurkuma, Zitrusfrüchten und Honig kombiniert.',
      'care':'Frisches Rhizom kühl lagern und vor Austrocknung schützen; getrockneten Ingwer trocken, dunkel und luftdicht aufbewahren.',
      'safety':'Bei empfindlichem Magen oder Medikamenteneinnahme individuelle Verträglichkeit beachten. Konzentrierte Extrakte sind nicht mit Küchenmengen gleichzusetzen.'
    },

    'Weihrauch': {
      'botanical_name':'Boswellia-Arten, insbesondere Boswellia sacra und B. papyrifera',
      'properties':'Aromatisches Baumharz; Handelsware kann aus verschiedenen Boswellia-Arten stammen. Herkunft und Art möglichst dokumentieren.',
      'body':'Material-Lehrtafel: Boswellia-Baum mit gefiederten Blättern, kleinen Blüten, Rindenverletzung und austretenden Harztränen. Harzstücke in unterschiedlichen Größen und Farbtönen zeigen.',
      'traditional_uses':'Weihrauch wird seit Jahrhunderten in religiösen, zeremoniellen und häuslichen Räuchertraditionen verschiedener Regionen verwendet. In moderner Symbolik häufig mit Sammlung, Gebet, Reinigung und Würde verbunden. Das beschreibt Überlieferung, keine medizinische Wirkung.',
      'pairings':'Kohle: winzige Menge auf vollständig durchgeglühter Kohle für kräftigen Rauch. Sieb: mit Sand- oder geeigneter Räucherfolie arbeiten, da Harz schmilzt und klebt; niedrige Hitze und kleine Stücke. Duftlich mit Myrrhe, Benzoe oder Zedernholz kombinierbar; Mischungen einzeln testen.',
      'care':'Trocken, kühl, dunkel und luftdicht lagern. Vor Wärme und Feuchtigkeit schützen.',
      'charging':'Als Naturharz braucht Weihrauch keine energetische Aufladung. Eine symbolische Widmung vor dem Räuchern ist möglich.',
      'wearing':'Nicht einnehmen und nicht unverdünnt auf die Haut geben. Nur Räucherqualität für den vorgesehenen Zweck verwenden.',
      'safety':'Rauch nicht direkt einatmen. Gut lüften und bei Asthma, Atemwegserkrankungen, Schwangerschaft, Kindern oder Haustieren auf Rauch verzichten. Glut und Gefäße nie unbeaufsichtigt lassen.'
    },
    'Myrrhe': {
      'botanical_name':'Commiphora-Arten, Handelsware botanisch je nach Herkunft prüfen',
      'properties':'Rötlich-braunes bis bernsteinfarbenes aromatisches Harz aus Commiphora-Arten; Herkunft und Handelsqualität variieren.',
      'body':'Material-Lehrtafel: Commiphora-Strauch/Baum, Blätter, Blüten und Harzaustritt an der Rinde; Harztränen im Detail.',
      'traditional_uses':'Myrrhe ist in verschiedenen antiken und religiösen Duft- und Räuchertraditionen belegt. In moderner Symbolik wird sie teils mit Besinnung, Übergang und Schutz verbunden; regionale Bedeutungen unterscheiden sich.',
      'pairings':'Kohle: sehr kleine Menge auf vollständig durchgeglühter Kohle, da der Rauch intensiv sein kann. Sieb: niedrige Temperatur, Sand- oder geeignete Räucherfolie gegen klebrige Rückstände. Duftlich mit Weihrauch, Benzoe oder milden Hölzern testen.',
      'care':'Trocken, dunkel und luftdicht lagern; vor Wärme und Feuchtigkeit schützen.',
      'charging':'Keine energetische Aufladung erforderlich; persönliche Intention ist eine symbolische Praxis.',
      'wearing':'Nicht einnehmen oder unverdünnt auf die Haut geben.',
      'safety':'Nur Räucherqualität verwenden. Rauch kann Atemwege reizen; lüften, kleine Mengen und Glut niemals unbeaufsichtigt lassen.'
    },
    'Echter Salbei': {
      'traditional_uses':'Anwendungen des getrockneten Krauts: Küchengewürz und traditionelles Teekraut; als Räucherstoff wird Salbei in unterschiedlichen europäischen und modernen Ritualtraditionen genutzt. Symbolische Zuschreibungen wie Klärung oder Schutz sind Überlieferung, keine medizinischen Wirkversprechen. Tinkturen, Salben und konzentrierte Extrakte nicht ohne geprüfte Rezeptur und Fachinformation herstellen.',
      'pairings':'Räucherung: auf dem Sieb bei niedriger Hitze für einen milderen Duft; auf Kohle nur eine kleine Prise, da Blattmaterial schnell verbrennt. Duftlich mit Rosmarin, Wacholder oder wenig Weihrauch kombinierbar. Nicht mit unbekannten Kräutern mischen.',
      'care':'Blätter luftig und schattig vollständig trocknen. Trocken, dunkel und luftdicht lagern.',
      'safety':'Enthält je nach Chemotyp Thujon. Ätherisches Öl nicht eigenständig innerlich anwenden. Rauch nicht direkt inhalieren; bei Atemwegsproblemen vermeiden.'
    },
    'Lavendel': {
      'traditional_uses':'Verwendung: Blüten als Duftkissen, Potpourri und Räucherstoff; in der Küche ausschließlich Lebensmittelqualität. Traditionell auch als Tee bekannt, doch Eignung, Dosierung und Gegenanzeigen müssen für die konkrete Zubereitung geprüft werden. Tinkturen, Ölauszüge und Salben sind unterschiedliche Zubereitungen und nicht untereinander austauschbar. Volkskundlich häufig mit Ruhe und Schutz verbunden.',
      'pairings':'Räucherung: auf dem Sieb bei niedriger Hitze, da Blüten schnell verbrennen; auf Kohle nur winzige Mengen am Rand bzw. auf einer geeigneten Hitzeschutzschicht. Duftlich mit Rose, Melisse oder wenig Weihrauch kombinierbar.',
      'safety':'Ätherisches Öl ist hoch konzentriert, kann reizen und Allergien auslösen. Nicht unverdünnt anwenden oder einnehmen. Rauch bei Atemwegsproblemen meiden.'
    },
    'Echte Kamille': {
      'traditional_uses':'Blüten werden traditionell als Tee und in äußerlichen Waschungen oder Umschlägen verwendet; kosmetische Produkte benötigen eine geeignete, hygienische Rezeptur. Für Tinkturen und Salben nur geprüfte Fachrezepturen nutzen. Nicht als Ersatz für medizinische Behandlung verstehen.',
      'pairings':'Für Duftmischungen eher mild und sparsam; Räucherung auf dem Sieb bei niedriger Hitze. Blüten auf Kohle verbrennen schnell und können bitter riechen. Bei Korbblütler-Allergie meiden.',
      'safety':'Korbblütler können allergische Reaktionen auslösen. Nicht auf unbekannte oder offene Hautstellen geben; nur sichere Pflanzenbestimmung und saubere Ausgangsware.'
    },
    'Ringelblume': {
      'traditional_uses':'Blütenblätter werden traditionell für Ölauszüge und daraus hergestellte Salben sowie für dekorative Kräutermischungen verwendet. Für Hautprodukte nur hygienisch einwandfreie, vollständig getrocknete Blüten und eine fachlich geprüfte Rezeptur nutzen. Kein Ersatz für Wundbehandlung.',
      'pairings':'Als Duftstoff beim Räuchern eher zurückhaltend; auf dem Sieb mit niedriger Hitze testen. Auf Kohle nur sehr kleine Mengen. In symbolischen Mischungen wird sie teils mit Schutz und Zuversicht verbunden.',
      'safety':'Korbblütler-Allergie beachten. Selbstgemachte wasserhaltige Salben können mikrobiell verderben; Konservierung und Haltbarkeit nicht schätzen.'
    },
    'Rosmarin': {
      'traditional_uses':'Blätter dienen als Küchengewürz und werden traditionell auch als Duft- und Räucherkraut verwendet. Ölmazerate und Tinkturen sind konzentriertere Zubereitungen; nicht mit ätherischem Öl gleichsetzen. In europäischen Bräuchen regional mit Erinnerung und Schutz verbunden.',
      'pairings':'Räucherung: auf dem Sieb bei moderater, niedriger Hitze; auf Kohle nur eine kleine Prise, da Nadeln rasch verbrennen. Duftlich mit Wacholder, Salbei oder Weihrauch kombinierbar.',
      'safety':'Ätherisches Öl ist konzentriert und kann reizen. Keine eigenständige innere Anwendung konzentrierter Präparate. Rauch nicht direkt inhalieren.'
    },
    'Beifuß': {
      'traditional_uses':'Beifuß wurde regional als Gewürz- und Brauchtumspflanze genutzt; getrocknete Blätter und Blütenstände kommen in europäischen Räuchertraditionen vor. Moderne symbolische Zuordnungen umfassen Übergänge und Schutz, sind aber nicht einheitlich. Tee, Tinktur oder Salbe nicht ohne fachliche Prüfung empfehlen.',
      'pairings':'Räucherung: kleine Mengen auf dem Sieb bei niedriger Hitze; Kohle erzeugt deutlich stärkeren Rauch. Duftlich mit Wacholder, Rosmarin oder wenig Weihrauch kombinierbar. Erst einzeln testen.',
      'safety':'Artemisia-Arten können allergene und pharmakologisch aktive Inhaltsstoffe enthalten. Nicht zur Selbstmedikation empfehlen; bei Schwangerschaft, Allergien oder Atemwegsproblemen vermeiden. Rauchbelastung beachten.'
    },
    'Fichtenharz': {
      'traditional_uses':'Fichtenharz wurde regional als Werkstoff und Räucherstoff genutzt. In moderner Räucherfolklore wird es teils mit Wald, Erdung und Schutz verbunden; symbolische Zuschreibung, keine nachgewiesene Wirkung.',
      'pairings':'Sieb: sehr kleine Menge auf Sand oder geeigneter Räucherfolie, da Harz schmilzt und klebt. Kohle: winzige Menge auf vollständig durchgeglühter Kohle. Duftlich mit Wacholderholz oder Weihrauch kombinierbar.',
      'safety':'Nur sauberes, naturbelassenes Harz verwenden. Harz kann heiß schmelzen und stark rauchen; Rauch nicht einatmen, gut lüften, nie unbeaufsichtigt erhitzen.'
    },
    'Amethyst': {
      'botanical_name':'Quarz, violette Varietät (SiO₂)',
      'habitat':'Geologische Bildung in Hohlräumen und Klüften verschiedener Gesteine; Fundorte weltweit.',
      'parts_used':'Mineralstufe, Kristall oder Trommelstein.',
      'properties':'Violette Quarzvarietät; Härte 7 nach Mohs, keine ausgeprägte Spaltbarkeit, muscheliger Bruch.',
      'season':'Keine saisonale Verfügbarkeit; Fund- und Handelsherkunft dokumentieren.',
      'body':'Mineraltafel: Kristalle gehören zum trigonalen Quarzsystem und zeigen häufig sechsseitige Prismen mit pyramidalem Abschluss. Farbe kann zoniert sein. Mineralogische Eigenschaften sind von symbolischen Bedeutungen zu trennen.',
      'traditional_uses':'In moderner Steintradition wird Amethyst häufig mit Ruhe, Besinnung, Klarheit und Meditation verbunden. Das sind überlieferte bzw. persönliche Symbolzuordnungen, keine nachgewiesenen Wirkungen.',
      'pairings':'In vielen modernen Sammlungen wird Amethyst mit Bergkristall oder Rosenquarz kombiniert. Es gibt keine allgemein gültige Verträglichkeitslehre. Physisch getrennt von weicheren Steinen wie Calcit oder Fluorit lagern, damit diese nicht verkratzen.',
      'care':'Mit einem weichen, trockenen Tuch reinigen. Keine aggressiven Reiniger, Salzbäder oder Ultraschall bei unbekannter Behandlung, Rissen oder Einschlüssen verwenden.',
      'charging':'Symbolisch wird häufig sanftes Mondlicht oder eine persönliche Ruhe-/Meditationspraxis gewählt. Längere direkte Sonne vermeiden, da die violette Farbe ausbleichen kann. „Entladen“ ist ein spirituelles Ritual, kein messbarer physikalischer Vorgang.',
      'wearing':'Als Anhänger, Ring oder Trommelstein tragbar. Vor Stößen schützen und bei Schmuck die Fassung regelmäßig prüfen.',
      'safety':'Nicht schleifen oder bohren ohne geeignete Schutzmaßnahmen; mineralischer Staub darf nicht eingeatmet werden. Keine Heilwirkung wissenschaftlich belegt.'
    },
    'Bergkristall': {
      'botanical_name':'Quarz, farblose Varietät (SiO₂)',
      'habitat':'Klüfte, Pegmatite und hydrothermale Gänge; weltweit verbreitet.',
      'parts_used':'Kristallstufen, Rohstücke oder Trommelsteine.',
      'properties':'Farbloser bis nahezu farbloser Quarz; Härte 7 nach Mohs; glasglänzend.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Typische sechsseitige Prismen mit rhomboedrischen Endflächen. Einschlüsse und Risse können natürlich sein. Fundort und Behandlung dokumentieren.',
      'traditional_uses':'Bergkristall wird in modernen Steintraditionen oft mit Klarheit, Fokus und Neutralität verbunden. Das beschreibt Symbolik, keine wissenschaftlich belegte Wirkung.',
      'pairings':'Wird häufig als neutraler Kombinationsstein mit vielen anderen Mineralien verwendet. Eine verbindliche energetische Kompatibilitätsliste gibt es nicht. Wegen seiner Härte weichere Steine getrennt lagern.',
      'care':'Mit weichem Tuch reinigen. Bei Rissen, Klebungen oder unbekannten Behandlungen keine Ultraschall- oder Dampfreinigung; vor harten Stößen schützen.',
      'charging':'Mondlicht oder eine persönliche Intention sind verbreitete symbolische Methoden. Direkte Sonne ist für die symbolische Praxis nicht nötig; keine Wärmebehandlung.',
      'wearing':'Als Anhänger oder Handschmeichler nutzbar. Kristallspitzen und Bruchkanten auf scharfe Stellen prüfen.',
      'safety':'Schneidende Bruchkanten möglich. Beim Bearbeiten Staub vermeiden und Schutzbrille verwenden. Keine wissenschaftlich belegte Heilwirkung.'
    },
    'Rosenquarz': {
      'botanical_name':'Quarz, rosa Varietät (SiO₂)',
      'habitat':'Vor allem Pegmatite und quarzreiche Gesteine; bekannte Vorkommen weltweit.',
      'parts_used':'Rohstein, Kristallmasse oder Trommelstein.',
      'properties':'Rosa Quarz, meist massig und selten deutlich kristallisiert; Härte 7 nach Mohs.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Die rosa Farbe entsteht durch Spurenelemente bzw. mikroskopische Einschlüsse. Massiger Rosenquarz ist von seltenem kristallinem Rosaquarz zu unterscheiden.',
      'traditional_uses':'Rosenquarz wird in moderner Steintradition oft mit Selbstfürsorge, Zuneigung, Mitgefühl und Herzlichkeit verbunden. Diese Symbolik ist nicht wissenschaftlich belegt.',
      'pairings':'Häufige symbolische Kombinationen sind Amethyst und Bergkristall. Es gibt keine allgemein gültigen Regeln, welche Steine sich energetisch vertragen. Weichere Materialien separat aufbewahren, damit die Oberfläche nicht beschädigt wird.',
      'care':'Mit weichem Tuch und bei Bedarf wenig klarem Wasser reinigen, anschließend gut trocknen. Keine Säuren, Salze oder aggressiven Mittel. Längere direkte Sonne vermeiden, da die Farbe verblassen kann.',
      'charging':'Mondlicht oder eine persönliche Meditation werden häufig als symbolische Aufladung genutzt. Keine starke Hitze oder langes Sonnenbad.',
      'wearing':'Als Schmuck oder Handschmeichler tragbar. Vor Kratzern, Stößen und Kosmetika schützen.',
      'safety':'Nicht als Wasserstein zur Herstellung von Trinkwasser verwenden; Mineralien können Verunreinigungen enthalten. Keine wissenschaftlich belegte Heilwirkung.'
    },
    'Schwarzer Turmalin': {
      'botanical_name':'Schorl, Turmalingruppe',
      'habitat':'Pegmatite und metamorphe Gesteine; weltweit.',
      'parts_used':'Kristall, Rohstück oder Trommelstein.',
      'properties':'Schorl ist meist tiefschwarz bis schwarzbraun, mit glasigem Glanz und deutlicher Längsstreifung. Härte etwa 7–7,5 nach Mohs; spröde und ohne perfekte Spaltbarkeit.',
      'season':'Keine saisonale Verfügbarkeit; Fundort und Handelsherkunft dokumentieren.',
      'body':'Mineraltafel: Langprismatische, längsgestreifte Kristalle mit oft dreieckigem Querschnitt. Schorl ist ein eisenreiches Endglied der Turmalingruppe; Rohstein, Trommelstein und gefärbte Imitate unterscheiden.',
      'traditional_uses':'In moderner Steinfolklore wird schwarzer Turmalin oft mit Abgrenzung, Erdung und Schutzsymbolik verbunden. Das ist eine kulturelle bzw. persönliche Zuordnung, keine nachgewiesene Schutzwirkung.',
      'pairings':'Symbolische Kombinationen variieren; häufig wird er mit Bergkristall oder Amethyst arrangiert. Eine allgemeingültige energetische Unverträglichkeitsliste gibt es nicht. Physisch vor härteren oder scharfkantigen Stücken schützen und getrennt lagern.',
      'care':'Mit weichem trockenem Tuch oder Pinsel reinigen. Keine aggressiven Chemikalien; bei Rissen oder unbekannter Behandlung keine Ultraschall- oder Dampfreinigung.',
      'charging':'Wenn du es symbolisch nutzen möchtest: persönliche Intention oder ein trockener Platz bei deinen Sammlungsstücken. Wasser, Salz und starke Hitze sind nicht nötig.',
      'wearing':'Als polierter Anhänger oder Trommelstein tragbar. Rohkristalle auf scharfe Kanten prüfen und sicher fassen; beim Bearbeiten Staub vermeiden.',
      'safety':'Bruchstücke können scharfe Kanten besitzen. Beim Sägen oder Schleifen mineralischen Staub nicht einatmen. Keine wissenschaftlich belegte Schutz- oder Heilwirkung.'
    },
    'Meersalz': {
      'botanical_name':'Natriumchlorid (NaCl), durch Verdunstung von Meerwasser gewonnen',
      'habitat':'Salinen und Verdunstungsbecken an Küsten.',
      'parts_used':'Kristallines Salz.',
      'properties':'Überwiegend Natriumchlorid; Farbe und Spurenelemente variieren je nach Herkunft und Verarbeitung.',
      'season':'Herstellung abhängig von Klima und Salinenbetrieb.',
      'body':'Materialtafel: Kristallines Salz mit würfeligem Kristallsystem. Körnung, Feuchte und Mineralanteile hängen von Gewinnung und Aufbereitung ab. Trocken und dicht verschlossen lagern.',
      'safety':'Nicht mit Badesalz oder technischem Salz verwechseln. Salz nicht übermäßig verzehren; bei empfindlichen Oberflächen kann es korrosiv wirken.'
    },
    'Sojawachs': {
      'botanical_name':'Pflanzliches Wachsprodukt aus Sojaöl (Glycine max)',
      'habitat':'Industriell aus Sojabohnenöl hergestellt; Herkunft je nach Lieferkette.',
      'parts_used':'Aufbereitetes, meist gehärtetes Pflanzenöl.',
      'properties':'Cremeweißes bis helles Wachs, meist für Kerzen und Formulierungen angeboten; Eigenschaften abhängig von Mischung und Hersteller.',
      'season':'Ganzjährig als Handelsware erhältlich.',
      'body':'Materialtafel: Sojawachs ist kein direkt von der Pflanze ausgeschiedenes Wachs, sondern ein verarbeitetes Pflanzenölprodukt. Schmelzpunkt, Haftung und Duftstoffverträglichkeit dem technischen Datenblatt entnehmen.',
      'safety':'Herstellerangaben zu Verarbeitungstemperatur und Zusätzen beachten. Geschmolzenes Wachs verursacht Verbrennungen; nicht unbeaufsichtigt erhitzen.'
    },
    'Honigbiene': {
      'botanical_name':'Apis mellifera L.',
      'habitat':'Vielfältige Lebensräume mit Blütenangebot; domestizierte und wildlebende Völker.',
      'parts_used':'Beobachtung des lebenden Tieres; keine Entnahme von Tieren oder Nestmaterial.',
      'properties':'Sozial lebende Hautflügler mit behaartem Körper, zwei Flügelpaaren und Pollensammelstrukturen an den Hinterbeinen.',
      'season':'Aktivität vor allem an milden Tagen vom Frühjahr bis Herbst.',
      'body':'Naturtafel: Arbeiterin mit Kopf, Brustabschnitt und gegliedertem Hinterleib; zwei Flügelpaare und Pollenkörbchen an den Hinterbeinen. Beobachtungen aus Abstand dokumentieren.',
      'safety':'Stichgefahr; bei bekannter Insektengiftallergie Abstand halten. Wildbienen und Honigbienen nicht fangen oder verletzen. Geschützte Arten und Nistplätze nicht beeinträchtigen.'
    },
    'Mauserfeder': {
      'botanical_name':'Vogelfeder – Artzuordnung nur anhand sicherer Merkmale',
      'habitat':'Natürlich abgeworfene Federn in Lebensräumen der jeweiligen Vogelart.',
      'parts_used':'Nur bereits natürlich abgefallene Feder als Fundstück.',
      'properties':'Federkiel mit Fahne aus Ästen und Häkchen; Form und Struktur unterscheiden sich nach Federfunktion.',
      'season':'Mauserzeiten variieren stark nach Vogelart.',
      'body':'Naturtafel: Feder mit Kiel, Spule, Schaft, Federästen und gegebenenfalls Häkchen. Kontur und Symmetrie können Hinweise auf Deck-, Schwung- oder Steuerfedern geben, reichen allein aber nicht immer zur Artbestimmung.',
      'safety':'In Deutschland können Besitz und Sammlung von Federn wildlebender Vogelarten rechtlich eingeschränkt sein. Keine Federn aus Nestern oder von lebenden Tieren entnehmen; Artenschutzrecht vor dem Behalten prüfen.'
    },
    'Citrin': {
      'botanical_name':'Quarz, gelbe bis goldbraune Varietät (SiO₂)',
      'habitat':'Quarzvorkommen; natürlich gelber Citrin ist vergleichsweise selten, Handelsware kann wärmebehandelter Amethyst sein.',
      'parts_used':'Rohkristall, Stufe oder Trommelstein.',
      'properties':'Quarz mit Härte 7 nach Mohs; Farbe und Behandlung können variieren.',
      'season':'Keine saisonale Verfügbarkeit; Handelsherkunft und mögliche Wärmebehandlung erfragen.',
      'body':'Mineraltafel: Quarzvarietät mit gelber bis brauner Färbung. Natürlicher Citrin ist von erhitztem Amethyst und anderen behandelten Quarzen zu unterscheiden.',
      'traditional_uses':'In moderner Steintradition oft mit Zuversicht, Kreativität und Fülle verbunden. Symbolische Zuschreibungen sind nicht wissenschaftlich belegt.',
      'pairings':'Häufig symbolisch mit Bergkristall oder Karneol kombiniert. Es gibt keine allgemein gültige energetische Verträglichkeitslehre. Weichere Steine getrennt lagern.',
      'care':'Mit weichem Tuch reinigen; keine aggressiven Chemikalien oder Ultraschall bei unbekannter Behandlung.',
      'charging':'Mondlicht oder persönliche Meditation sind verbreitete symbolische Methoden. Lange direkte Sonne vermeiden, um Farbveränderungen vorzubeugen.',
      'wearing':'Als Schmuck oder Handschmeichler tragbar; vor Stößen und Kratzern schützen.',
      'safety':'Keine wissenschaftlich belegte Heilwirkung. Mineralstaub beim Schleifen oder Bohren nicht einatmen.'
    },
    'Fluorit': {
      'botanical_name':'Fluorit / Flussspat (CaF₂)',
      'habitat':'Hydrothermale Gänge und verschiedene Lagerstätten weltweit.',
      'parts_used':'Kristallstufe, Rohstück oder Trommelstein.',
      'properties':'Calciumfluorid; Härte 4 nach Mohs, häufig farbig und mit deutlicher Spaltbarkeit.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Fluorit kristallisiert kubisch und zeigt oft würfelige Kristalle sowie auffällige Spaltflächen.',
      'traditional_uses':'In moderner Steintradition oft mit Konzentration, Ordnung und geistiger Klarheit verbunden; keine wissenschaftlich belegte Wirkung.',
      'pairings':'Symbolische Kombinationen variieren. Wegen der geringen Härte nicht lose mit härteren Steinen wie Quarz zusammen aufbewahren; Kratzgefahr.',
      'care':'Nur mit weichem, trockenem oder leicht feuchtem Tuch reinigen. Keine Säuren, Salze, Ultraschall oder starke Hitze.',
      'charging':'Wenn gewünscht, symbolisch mit Mondlicht oder einer persönlichen Meditation arbeiten. Keine direkte Sonne oder Wärme.',
      'wearing':'Als Schmuck nur mit schützender Fassung und achtsam tragen; Fluorit ist relativ weich und spaltbar.',
      'safety':'Nicht schleifen oder bohren ohne geeignete Schutzmaßnahmen. Staub nicht einatmen; keine Heilwirkung wissenschaftlich belegt.'
    },
    'Selenit': {
      'botanical_name':'Selenit, grobkristalline Varietät von Gips (CaSO₄·2H₂O)',
      'habitat':'Evaporitische Lagerstätten und sekundäre Ausfällungen.',
      'parts_used':'Platte, Stab oder Kristallstück.',
      'properties':'Gips mit Härte 2 nach Mohs; weich, spaltbar und empfindlich gegenüber Wasser.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Selenit ist eine Gipsvarietät, kein Quarz. Faserige oder klare Kristallflächen können leicht beschädigt werden.',
      'traditional_uses':'In moderner Steintradition häufig mit Ruhe und Reinigung symbolisch verbunden. Keine wissenschaftlich belegte Wirkung.',
      'pairings':'Energetische Regeln sind nicht einheitlich. Physisch getrennt von härteren Mineralien lagern, da Selenit sehr leicht verkratzt wird.',
      'care':'Ausschließlich trocken und sehr sanft mit einem weichen Tuch oder Pinsel reinigen. Kein Wasser, Salz, Essig oder Reinigungsmittel.',
      'charging':'Symbolisch mit einer persönlichen Intention oder trockenem Mondlichtplatz arbeiten. Keine Wasser- oder Salzbäder.',
      'wearing':'Für häufig getragenen Schmuck eher empfindlich; vor Feuchtigkeit, Schweiß, Stößen und Kratzern schützen.',
      'safety':'Nicht schleifen oder Staub erzeugen. Selenit nicht in Wasser legen; er kann sich dadurch verändern bzw. beschädigt werden.'
    },
    'Obsidian': {
      'botanical_name':'Natürliches vulkanisches Glas; überwiegend silikatische Schmelze',
      'habitat':'Vulkanische Regionen mit rasch abgekühlter Lava.',
      'parts_used':'Rohstück, polierter Stein oder Schmuckstein.',
      'properties':'Amorphes vulkanisches Glas; muscheliger Bruch und sehr scharfe Kanten möglich.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Obsidian besitzt keine Kristallstruktur. Bruchflächen können extrem scharf sein.',
      'traditional_uses':'In modernen Steintraditionen oft mit Abgrenzung, Schutz und Selbstreflexion verbunden; symbolische Zuschreibung, keine nachgewiesene Wirkung.',
      'pairings':'Symbolische Kombinationen unterscheiden sich je nach Tradition; keine verbindliche Verträglichkeitsliste. Scharfkantige Stücke getrennt und gepolstert lagern.',
      'care':'Polierte Stücke mit weichem Tuch reinigen. Nicht schleifen oder ungeschützt bearbeiten; scharfe Kanten vermeiden.',
      'charging':'Eine persönliche Widmung oder ruhige Meditation ist als symbolische Praxis möglich. Keine besondere physikalische Aufladung erforderlich.',
      'wearing':'Nur glatt poliert und mit sicherer Fassung tragen. Rohstücke mit scharfen Kanten nicht direkt am Körper tragen.',
      'safety':'Schnittgefahr durch scharfkantigen Bruch. Nicht unbeaufsichtigt in Reichweite von Kindern aufbewahren.'
    },
    'Labradorit': {
      'botanical_name':'Plagioklas-Feldspat, Labradorit-Reihe',
      'habitat':'Magmatische Gesteine, besonders basische Gesteine und Anorthosite.',
      'parts_used':'Polierter Trommelstein, Cabochon oder Rohstück.',
      'properties':'Feldspat mit charakteristischem irisierendem Farbspiel (Labradoreszenz); Härte etwa 6 bis 6,5.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Das Farbspiel entsteht durch Lichtinterferenz an feinen inneren Lamellen und ist winkelabhängig.',
      'traditional_uses':'In moderner Steintradition häufig mit Wandel, Intuition und Kreativität verbunden. Nicht wissenschaftlich belegt.',
      'pairings':'Kombinationen sind traditionsabhängig und nicht verbindlich. Vor Kratzern durch härtere Mineralien schützen.',
      'care':'Mit weichem Tuch reinigen; keine Säuren, Salze, Ultraschall oder starke Temperaturschwankungen.',
      'charging':'Symbolisch mit Mondlicht oder persönlicher Meditation möglich; direkte Sonne ist nicht nötig.',
      'wearing':'Als Anhänger oder Cabochon tragen; Kanten und Fassung vor dem Tragen prüfen.',
      'safety':'Keine Heilwirkung wissenschaftlich belegt. Rohstücke können Kanten oder Spaltflächen haben.'
    },
    'Tigerauge': {
      'botanical_name':'Quarz mit faseriger Pseudomorphose nach Krokydolith',
      'habitat':'Metamorphe Gesteine und quarzreiche Lagerstätten.',
      'parts_used':'Polierter Trommelstein, Cabochon oder Schmuckstein.',
      'properties':'Goldbraunes bis rotbraunes Quarzmaterial mit chatoyantem Lichtband; Härte etwa 7.',
      'season':'Keine saisonale Verfügbarkeit.',
      'body':'Mineraltafel: Das seidige Lichtband entsteht durch feine parallele Strukturen im Quarz.',
      'traditional_uses':'In moderner Steintradition oft mit Mut, Erdung und Entschlossenheit verbunden; nicht wissenschaftlich belegt.',
      'pairings':'Symbolische Kombinationen variieren; keine allgemein gültige Unverträglichkeitsregel. Härtere oder scharfkantige Stücke getrennt lagern.',
      'care':'Mit weichem Tuch und wenig Wasser reinigen, anschließend trocknen. Keine aggressiven Chemikalien.',
      'charging':'Wenn gewünscht, symbolisch mit persönlicher Intention oder Mondlicht arbeiten.',
      'wearing':'Als polierter Schmuck- oder Handschmeichlerstein tragbar; vor starken Stößen schützen.',
      'safety':'Keine wissenschaftlich belegte Heilwirkung. Unbekannte Rohmaterialien nicht schleifen oder Staub einatmen.'
    },
    'Muschelschale': {
      'botanical_name':'Mollusca – Schalenmaterial; Artbestimmung anhand des Fundes',
      'habitat':'Strände, Ufer und Gewässer; Fundortabhängig.',
      'parts_used':'Nur leere, natürlich angespülte Schale.',
      'properties':'Kalkhaltige Schale mit artspezifischer Form, Wachstumsringen und gegebenenfalls Schlossmerkmalen.',
      'season':'Ganzjährig auffindbar; Strandgut und Fundort dokumentieren.',
      'body':'Naturtafel: Schalenform, Wirbel, Schlossrand, Zuwachslinien und Skulptur dokumentieren. Muschelschalen bestehen überwiegend aus Calciumcarbonat und organischer Matrix.',
      'traditional_uses':'Leere Muschelschalen werden in unterschiedlichen Küsten- und Volkskultur-Kontexten als Erinnerungsstücke, Schmuck, Dekoration oder Symbol für Meer und Wandel genutzt. Bedeutung und Brauch sind regional verschieden.',
      'pairings':'Für Schmuck und Dekoration werden Muscheln oft mit Holz, Glas oder Baumwollband kombiniert. Metallfassungen können bei Feuchtigkeit korrodieren; trocken lagern. Keine lebenden Tiere oder geschützten Arten verwenden.',
      'care':'Trocken abbürsten oder mit einem leicht feuchten weichen Tuch abwischen. Kein Essig, keine Säuren und keine aggressiven Reiniger: Calciumcarbonat wird dadurch angegriffen. Danach vollständig trocknen.',
      'charging':'Eine symbolische Widmung oder ein Platz bei persönlichen Erinnerungsstücken ist möglich. Wasser- oder Salzbäder sind für die Schale nicht nötig und können sie beschädigen.',
      'wearing':'Als Anhänger nur mit einer passenden Fassung ohne Bohren verwenden. Bruchkanten prüfen und bei Rissen nicht direkt auf der Haut tragen.',
      'safety':'Keine lebenden Tiere sammeln. In Schutzgebieten und bei geschützten Arten gelten Entnahmeverbote; scharfkantige Bruchstücke vorsichtig handhaben.'
    },
  });

  /// Supplies transparent, category-aware guidance where a profile intentionally
  /// has no species-specific value yet. Existing curated text always wins.
  static Map<String, Map<String, String>> _complete(
      Map<String, Map<String, String>> source) {
    final expanded=Map<String,Map<String,String>>.from(source);
    const minerals=<String,Map<String,String>>{
      'Aventurin':{'botanical_name':'Grüner Aventurin, Quarzvarietät (SiO₂)','properties':'Grün durch Einschlüsse, meist Fuchsit; Härte etwa 6,5–7 nach Mohs. Farbe und Glitzern variieren.','body':'Mineraltafel: Quarz mit feinen plättchenförmigen Einschlüssen; Aventurinszenz kann glitzern. Handelsnamen und Färbungen prüfen.','traditional_uses':'In moderner Steinfolklore teils mit Zuversicht, Optimismus und Wachstum verbunden; Symbolik ist nicht wissenschaftlich belegt.','pairings':'Symbolische Zuordnungen sind nicht einheitlich. Physisch nicht lose mit weicheren Steinen wie Calcit, Fluorit oder Selenit lagern; Quarz kann sie verkratzen.','care':'Mit weichem Tuch reinigen; bei unbekannter Behandlung keine Säuren, Ultraschall oder starke Hitze.','charging':'Wenn gewünscht, symbolisch mit Mondlicht oder persönlicher Intention. Langes direktes Sonnenlicht ist nicht nötig.','wearing':'Als polierter Anhänger oder Trommelstein tragbar; vor Stößen und Kratzern schützen.'},
      'Achat':{'botanical_name':'Achat, gebänderter Chalcedon (SiO₂)','properties':'Mikrokristalliner Quarz mit oft konzentrischen Bändern; Härte etwa 6,5–7 nach Mohs. Natürliche und gefärbte Ware unterscheiden.','body':'Mineraltafel: Typisch sind gebänderte Lagen und feinkörniger Glanz; Muster sind sehr variabel.','traditional_uses':'In moderner Steinfolklore oft mit Stabilität und Ausgleich verbunden; keine belegte Wirkung.','pairings':'Symbolische Kombinationen variieren. Wegen der Quarzhärte getrennt von Calcit, Fluorit und Selenit aufbewahren.','care':'Mit weichem Tuch und bei Bedarf wenig Wasser; gefärbte oder behandelte Stücke vorsichtig reinigen.','charging':'Symbolisch mit persönlicher Intention oder Mondlicht; keine Wasser- oder Salzbäder nötig.','wearing':'Polierte Cabochons und Trommelsteine sind als Schmuck geeignet; Fassung prüfen.'},
      'Jaspis':{'botanical_name':'Jaspis, undurchsichtiger mikrokristalliner Quarz (SiO₂)','properties':'Undurchsichtiger, häufig rot, gelb, braun oder grün gemusterter Quarz; Härte etwa 6,5–7 nach Mohs.','body':'Mineraltafel: Feinkörniger, opaker Quarz mit mineralischen Einschlüssen und erdigen Mustern.','traditional_uses':'In moderner Steinfolklore teils mit Erdung und Beständigkeit verbunden; nicht wissenschaftlich belegt.','pairings':'Symbolische Zuordnungen sind nicht verbindlich. Physisch von weicheren Mineralien wie Calcit und Fluorit getrennt lagern.','care':'Weiches Tuch, bei Bedarf wenig Wasser; keine aggressiven Reiniger bei unbekannter Behandlung.','charging':'Eine persönliche Widmung oder Mondlicht ist als Symbolhandlung möglich; keine nachgewiesene energetische Aufladung.','wearing':'Als polierter Schmuck- oder Handschmeichlerstein nutzbar; Kanten und Fassung prüfen.'},
      'Karneol':{'botanical_name':'Karneol, orange bis rotbrauner Chalcedon (SiO₂)','properties':'Transluzenter bis opaker Chalcedon in Orange- und Rottönen; Härte etwa 6,5–7 nach Mohs.','body':'Mineraltafel: Feinkörnige Chalcedon-Varietät mit gleichmäßiger bis wolkiger Färbung. Handelsware kann gefärbt oder erhitzt sein.','traditional_uses':'In moderner Steinfolklore oft mit Tatkraft und Kreativität verbunden; Symbolik ist nicht belegt.','pairings':'Symbolische Kombinationen variieren. Quarz kann weichere Steine verkratzen; getrennt von Calcit, Fluorit und Selenit lagern.','care':'Mit weichem Tuch reinigen; bei Färbung oder Behandlung keine Lösungsmittel oder Ultraschall.','charging':'Symbolisch mit persönlicher Intention oder kurzem Mondlicht; intensive Sonne ist nicht erforderlich.','wearing':'Poliert als Anhänger, Ring oder Trommelstein tragbar; vor harten Stößen schützen.'},
      'Mondstein':{'botanical_name':'Mondstein, Feldspat der Orthoklas-Albit-Reihe','properties':'Feldspat mit bläulich-weißem bis silbrigem Schimmer (Adulareszenz); Härte etwa 6–6,5 nach Mohs, deutliche Spaltbarkeit.','body':'Mineraltafel: Der Schimmer entsteht durch Lichtstreuung an feinen Feldspat-Lamellen; Blickwinkel und Schliff beeinflussen das Erscheinungsbild.','traditional_uses':'In moderner Steinfolklore häufig mit Zyklen, Intuition und Neubeginn verbunden; nicht wissenschaftlich belegt.','pairings':'Symbolische Kombinationen sind traditionsabhängig. Physisch vor härteren Steinen, Stößen und Kratzern schützen; nicht lose mit Quarz lagern.','care':'Trockenes oder leicht feuchtes weiches Tuch; keine Ultraschallreinigung und keine starken Temperatursprünge.','charging':'Wenn gewünscht, symbolisch mit sanftem Mondlicht oder persönlicher Intention; keine Wasserbäder.','wearing':'Als Schmuck mit schützender Fassung tragen; wegen Spaltbarkeit vor Stößen schützen.'},
      'Lapislazuli':{'botanical_name':'Lapislazuli, Gestein aus Lazurit und Begleitmineralen','properties':'Tiefblaues Gestein, oft mit Pyritsprenkeln und weißem Calcit; Härte etwa 5–5,5 nach Mohs.','body':'Mineraltafel: Gestein mit Lazurit, möglichen Pyritpunkten und Calcitadern; Farbstoffe und Imitationen im Handel beachten.','traditional_uses':'Historisch als Schmuck- und Pigmentmaterial geschätzt; moderne Symbolik verbindet ihn teils mit Wahrheit und Ausdruck, nicht wissenschaftlich belegt.','pairings':'Symbolische Zuordnungen variieren. Physisch getrennt von Quarz und anderen härteren Steinen lagern; Calcitanteile reagieren empfindlich auf Säuren.','care':'Nur trocken oder mit kaum feuchtem weichen Tuch abwischen; keine Säuren, Salze, Ultraschall oder längeren Wasserkontakt.','charging':'Persönliche Widmung oder trockener, geschützter Platz; Wasser- und Salzbäder vermeiden.','wearing':'Als Schmuck tragbar, aber vor Schweiß, Kosmetik, Wasser und Kratzern schützen.'},
      'Sodalith':{'botanical_name':'Sodalith (Na₈(Al₆Si₆O₂₄)Cl₂)','properties':'Meist dunkelblau mit weißen Adern; Härte etwa 5,5–6 nach Mohs.','body':'Mineraltafel: Feldspatvertreter mit blauem Grund und häufig calcitischen weißen Adern.','traditional_uses':'In moderner Steinfolklore teils mit Klarheit und Kommunikation verbunden; keine wissenschaftliche Wirkung.','pairings':'Symbolische Kombinationen sind nicht verbindlich. Weicher als Quarz; getrennt von härteren Mineralien lagern.','care':'Mit weichem Tuch reinigen, Wasser nur kurz und sparsam; keine Säuren oder Ultraschall.','charging':'Symbolisch über persönliche Intention oder Mondlicht; keine Wasser- oder Salzbäder.','wearing':'Als Schmuck oder Trommelstein möglich; vor Stößen und Kratzern schützen.'},
      'Hämatit':{'botanical_name':'Hämatit (Fe₂O₃)','properties':'Eisenoxid, stahlgrau bis schwarz oder rötlich; Härte etwa 5,5–6,5 nach Mohs, Strichfarbe rotbraun.','body':'Mineraltafel: Metallischer Glanz bei polierten Stücken; Strichfarbe ist diagnostisch, aber nicht an Schmuckstücken prüfen.','traditional_uses':'In moderner Steinfolklore teils mit Erdung und Standfestigkeit verbunden; nicht wissenschaftlich belegt.','pairings':'Symbolische Kombinationen variieren. Physisch vor weicheren Steinen schützen; manche Hämatit-Imitate sind gebundene Pulverwerkstoffe.','care':'Trocken mit weichem Tuch reinigen; längere Feuchtigkeit vermeiden, besonders bei beschichteter oder rekonstruierter Ware.','charging':'Eine persönliche Widmung genügt als Symbolhandlung; keine Wasser- oder Salzbäder.','wearing':'Als polierter Schmuck tragbar; Beschichtung und Fassung prüfen, nicht schleifen oder Staub erzeugen.'},
      'Pyrit':{'botanical_name':'Pyrit (FeS₂)','properties':'Messinggelber, metallisch glänzender Sulfid-Kristall; Härte etwa 6–6,5 nach Mohs, oft würfelige Kristalle.','body':'Mineraltafel: Häufig würfelige oder pentagondodekaedrische Kristalle mit metallischem Glanz. Kann bei Feuchtigkeit oxidieren.','traditional_uses':'In moderner Steinfolklore teils mit Fülle und Tatkraft verbunden; Symbolik ist nicht belegt.','pairings':'Symbolische Kombinationen sind uneinheitlich. Trocken getrennt lagern; Pyrit kann bei Feuchtigkeit oxidieren und andere Stücke verfärben.','care':'Trocken aufbewahren und nur trocken abstauben. Kein Wasser, Salz oder Säure; bei Oxidationsspuren separat lagern.','charging':'Nur persönliche Intention oder trockener Platz; keine Wasser-, Salz- oder Rauchbehandlung.','wearing':'Nur stabil versiegelte bzw. geeignete Schmuckstücke tragen; Rohpyrit nicht dauerhaft auf feuchter Haut.'},
      'Calcit':{'botanical_name':'Calcit (CaCO₃)','properties':'Calciumcarbonat in vielen Farben; Härte 3 nach Mohs, perfekte Spaltbarkeit.','body':'Mineraltafel: Häufig rhomboedrische Spaltstücke; reagiert mit Säuren unter Aufbrausen.','traditional_uses':'In moderner Steinfolklore je nach Farbe mit Klarheit oder Ruhe verbunden; keine belegte Wirkung.','pairings':'Symbolische Zuordnungen sind nicht verbindlich. Physisch unbedingt getrennt von Quarz, Topas und härteren Steinen lagern; Kratzgefahr.','care':'Trocken mit weichem Tuch reinigen. Kein Essig, Säure, Salz, Ultraschall oder längeres Wasserbad.','charging':'Wenn gewünscht, trocken und symbolisch mit persönlicher Intention; Sonne, Salz und Wasser vermeiden.','wearing':'Als Schmuck nur mit schützender Fassung und achtsam tragen; leicht zu verkratzen.'},
      'Howlith':{'botanical_name':'Howlith (Ca₂B₅SiO₉(OH)₅)','properties':'Weiß bis cremefarben mit grauen Adern; Härte etwa 3,5 nach Mohs. Gefärbte Imitationen als Türkis werden verkauft.','body':'Mineraltafel: Poröses Boratmineral mit charakteristischem grauem Adernetz; gefärbte Ware kann imitiert sein.','traditional_uses':'In moderner Steinfolklore teils mit Geduld und Ruhe verbunden; keine wissenschaftliche Wirkung.','pairings':'Symbolische Kombinationen variieren. Wegen geringer Härte und Porosität getrennt von Quarz und anderen härteren Steinen lagern.','care':'Trocken mit weichem Tuch reinigen; Wasser, Öle, Lösungsmittel und Ultraschall vermeiden.','charging':'Nur trockene persönliche Widmung oder Meditation; keine Wasser- oder Salzbäder.','wearing':'Als Schmuck nur geschützt und trocken tragen; empfindlich gegenüber Schweiß, Kosmetik und Kratzern.'},
      'Malachit':{'botanical_name':'Malachit (Cu₂CO₃(OH)₂)','properties':'Grünes Kupfercarbonat mit gebänderten Mustern; Härte etwa 3,5–4 nach Mohs.','body':'Mineraltafel: Typische hell- und dunkelgrüne Bänder; Kupfermineral, nicht als Trinkwasserstein verwenden.','traditional_uses':'Historisch als Schmuck- und Dekorationsstein genutzt; moderne Symbolik teils Wandel und Schutz, nicht wissenschaftlich belegt.','pairings':'Symbolische Kombinationen variieren. Wegen geringer Härte getrennt von Quarz lagern; nicht mit Säuren oder Wasser reinigen.','care':'Trocken mit weichem Tuch. Nicht schleifen, bohren, erhitzen oder mit Säuren behandeln; Staub vermeiden.','charging':'Symbolisch mit persönlicher Intention an trockenem Ort; keine Wasser-, Salz- oder Rauchrituale.','wearing':'Nur poliert, versiegelt und sicher gefasst tragen; nicht an Schleimhäute bringen oder als Wasserstein nutzen.'},
      'Amazonit':{'botanical_name':'Amazonit, Mikroklin-Feldspat','properties':'Türkisgrüner bis blaugrüner Feldspat; Härte etwa 6–6,5 nach Mohs.','body':'Mineraltafel: Mikroklin mit charakteristischer blaugrüner Farbe und teils weißer Gitterzeichnung.','traditional_uses':'In moderner Steinfolklore teils mit Ausdruck und Ausgleich verbunden; nicht wissenschaftlich belegt.','pairings':'Symbolische Kombinationen sind nicht einheitlich. Vor härteren Mineralien und Stößen schützen; getrennt von Quarz lagern.','care':'Mit weichem Tuch und wenig Wasser reinigen, anschließend trocknen; keine Säuren oder Ultraschall.','charging':'Persönliche Widmung oder Mondlicht als Symbolhandlung; keine Salz- oder Wasserbäder.','wearing':'Als Schmuck tragbar, aber vor Stößen und Kratzern schützen.'},
      'Granat':{'botanical_name':'Granatgruppe, z. B. Almandin oder Pyrop','properties':'Häufig dunkelrot, aber auch grün, orange oder braun; Härte je nach Art etwa 6,5–7,5 nach Mohs.','body':'Mineraltafel: Granat ist eine Mineralgruppe; genaue Art und Farbe anhand der Zusammensetzung bestimmen.','traditional_uses':'In moderner Steinfolklore teils mit Lebenskraft und Beständigkeit verbunden; keine belegte Wirkung.','pairings':'Symbolische Zuordnungen variieren. Physisch vor weicheren Steinen schützen; Härte hängt von der Granatart ab.','care':'Weiches Tuch, bei Bedarf wenig Wasser; keine aggressiven Chemikalien bei unbekannter Behandlung.','charging':'Eine persönliche Intention oder Mondlicht sind symbolische Optionen; keine physikalische Aufladung.','wearing':'Als Schmuck gut geeignet, Fassung und Kanten regelmäßig prüfen.'},
      'Jade':{'botanical_name':'Jadeit oder Nephrit – Handelsname muss genauer bestimmt werden','properties':'Grün, weiß, lavendel oder andere Farben; Härte Jadeit etwa 6,5–7, Nephrit etwa 6–6,5 nach Mohs.','body':'Mineraltafel: Jade bezeichnet zwei verschiedene Minerale/Gesteine. Jadeit und Nephrit nicht ohne Prüfung gleichsetzen; Behandlungen dokumentieren.','traditional_uses':'In verschiedenen Kulturen historisch bedeutsam; konkrete Bedeutungen sind kulturgebunden und nicht pauschal übertragbar.','pairings':'Keine universelle energetische Verträglichkeitslehre. Physisch nach Härte und Behandlung getrennt lagern; unbekannte gefärbte Stücke separat halten.','care':'Mit weichem Tuch und wenig Wasser, danach trocknen; keine Säuren, Ultraschall oder starke Hitze bei unbekannter Behandlung.','charging':'Persönliche Widmung als Symbolhandlung; keine Salz- oder Wasserbäder nötig.','wearing':'Als Schmuck tragbar; Echtheit, Behandlung und Fassung prüfen.'},
      'Türkis':{'botanical_name':'Türkis (CuAl₆(PO₄)₄(OH)₈·4H₂O)','properties':'Blau bis grün, oft mit dunkler Matrix; Härte etwa 5–6 nach Mohs, porös und empfindlich.','body':'Mineraltafel: Hydratisiertes Kupfer-Aluminium-Phosphat; viele Handelsstücke sind stabilisiert, gefärbt oder rekonstituiert.','traditional_uses':'Historisch in Schmuck und regionalen Kulturen bedeutsam; moderne Symbolik ist traditionsabhängig und keine nachgewiesene Wirkung.','pairings':'Keine allgemeine energetische Unverträglichkeitsliste. Physisch vor härteren Steinen, Säuren, Ölen, Schweiß und Kosmetik schützen.','care':'Trocken mit weichem Tuch reinigen; kein Wasserbad, Salz, Ultraschall, Parfüm oder Haushaltsreiniger.','charging':'Symbolische Widmung an trockenem Platz; Wasser, Salz und Rauch vermeiden.','wearing':'Als Schmuck vorsichtig tragen; vor Schweiß, Kosmetik und Stößen schützen.'},
      'Unakit':{'botanical_name':'Unakit, Gestein aus Epidot, Feldspat und Quarz','properties':'Grün-rosa gesprenkeltes Gestein; Härte abhängig von Mineralanteilen ungefähr 6–7 nach Mohs.','body':'Mineraltafel: Charakteristische Kombination aus grünem Epidot und rosa Feldspat, oft mit Quarz.','traditional_uses':'In moderner Steinfolklore teils mit Wachstum und Ausgleich verbunden; nicht wissenschaftlich belegt.','pairings':'Symbolische Kombinationen variieren. Vor härteren Steinen und scharfkantigen Stücken schützen.','care':'Mit weichem Tuch und wenig Wasser; keine aggressiven Reiniger bei unbekannter Behandlung.','charging':'Persönliche Intention oder Mondlicht als symbolische Praxis; keine Wasser- oder Salzbäder.','wearing':'Als polierter Trommelstein oder Schmuck tragbar; Fassung prüfen.'},
      'Rhodonit':{'botanical_name':'Rhodonit (MnSiO₃)','properties':'Rosa bis rot mit schwarzen Manganoxid-Adern; Härte etwa 5,5–6,5 nach Mohs.','body':'Mineraltafel: Rosa Mangansilikat, häufig mit dunklen Adern; Zusammensetzung und Begleitminerale variieren.','traditional_uses':'In moderner Steinfolklore teils mit Mitgefühl und Versöhnung verbunden; keine belegte Wirkung.','pairings':'Symbolische Kombinationen sind nicht einheitlich. Wegen mittlerer Härte vor Quarzkratzern schützen.','care':'Mit weichem Tuch und wenig Wasser, danach trocknen; keine Säuren oder Ultraschall.','charging':'Wenn gewünscht, persönliche Widmung oder Mondlicht; keine Wasser- oder Salzbäder.','wearing':'Poliert als Anhänger oder Handschmeichler; vor Stößen schützen.'},
      'Schungit':{'botanical_name':'Kohlenstoffreiches Gestein, Zusammensetzung und Qualität variieren','properties':'Schwarz, matt bis metallisch; Mohs-Härte und Zusammensetzung variieren mit dem Material.','body':'Mineraltafel: Handelsname umfasst unterschiedliche kohlenstoffreiche Gesteine. Herkunft und Analyse sind wichtiger als pauschale Qualitätsversprechen.','traditional_uses':'Moderne esoterische Zuordnungen sind uneinheitlich; keine wissenschaftlich belegte Schutz- oder Heilwirkung.','pairings':'Keine verlässliche energetische Unverträglichkeitsliste. Physisch nach Härte und möglichem Abrieb getrennt lagern.','care':'Trocken abwischen; unbekannte Rohstücke nicht wässern oder als Trinkwasserfilter verwenden. Staub vermeiden.','charging':'Persönliche symbolische Widmung möglich; keine Wasser- oder Salzbäder.','wearing':'Nur staubarme, stabile und geprüfte Schmuckware tragen; Rohmaterial nicht schleifen oder einatmen.'},
    };
    expanded.addAll(minerals.map((name,fields)=>MapEntry(name,{
      'habitat':'Fundorte und Handelsherkunft variieren; Lieferant und Fundort dokumentieren.',
      'parts_used':'Rohstück, Kristallstufe oder polierter Trommelstein.',
      'season':'Keine saisonale Verfügbarkeit; Herkunft und mögliche Behandlung dokumentieren.',
      'safety':'Keine wissenschaftlich belegte Heilwirkung. Rohmineralien nicht schleifen oder Staub einatmen; unbekannte Steine nicht in Trinkwasser legen.',
      ...fields,
    })));
    expanded['Flieder']={
      'botanical_name':'Syringa vulgaris L.',
      'habitat':'Gärten, Parks, Hecken und verwilderte Siedlungsränder; ursprünglich Südosteuropa.',
      'parts_used':'Blütenstände und Blätter als getrennt dokumentiertes Anschauungs- und Duftmaterial.',
      'properties':'Sommergrüner Strauch mit gegenständigen, breit herzförmigen Blättern und dichten rispigen Blütenständen; Blüten meist violett, lilafarben oder weiß.',
      'season':'Blüte je nach Klima meist April bis Mai.',
      'body':'Botanische Lehrtafel: Verholzter Strauch mit gegenständigen, breit herzförmigen Blättern. Die kleinen vierzähligen Einzelblüten stehen in großen, aufrechten bis überhängenden Rispen. Blütenfarbe und Duft sind sortenabhängig.',
      'traditional_uses':'Flieder wird vor allem als Zier- und Duftpflanze genutzt. In moderner Symbolik wird er teils mit Frühling, Erinnerung und Neubeginn verbunden; regionale Überlieferungen getrennt belegen.',
      'pairings':'Als Duft- und Dekorationspflanze mit Rose oder anderen Frühlingsblüten kombinierbar. Nicht automatisch als Räucher-, Tee- oder Hautanwendung geeignet; keine unbekannten Pflanzenteile mischen.',
      'care':'Blüten frisch für Dekoration nutzen oder luftig und schattig trocknen; vollständig trocken und lichtgeschützt lagern. Duft kann beim Trocknen nachlassen.',
      'charging':'Eine persönliche symbolische Widmung ist möglich; keine besondere Aufladung nötig.',
      'wearing':'Nicht als Schmuck- oder Kosmetikmaterial verwenden, wenn Herkunft und Verträglichkeit ungeprüft sind. Für Dekoration außerhalb der Reichweite von Kindern und Haustieren lagern.',
      'safety':'Nicht als essbare oder medizinische Pflanze empfehlen. Pflanzenteile nicht einnehmen oder verräuchern, wenn Eignung und sichere Bestimmung nicht fachlich geprüft sind.',
    };
    final result=<String,Map<String,String>>{};
    for(final entry in expanded.entries) {
      final name=entry.key;
      final p=Map<String,String>.from(entry.value);
      final botanical=(p['botanical_name']??'').toLowerCase();
      final mineral=botanical.contains('quarz')||botanical.contains('mineral')||
        botanical.contains('sio2')||name=='Schwarzer Turmalin'||
        ['Amethyst','Bergkristall','Rosenquarz','Citrin','Fluorit','Selenit',
          'Obsidian','Labradorit','Tigerauge'].contains(name);
      final animal=['Muschelschale','Mauserfeder','Honigbiene'].contains(name);
      if(!p.containsKey('traditional_uses')) {
        p['traditional_uses']=mineral
          ? 'In der modernen Stein- und Sammelkultur wird $name teils symbolisch verwendet. Bedeutungen unterscheiden sich je nach Quelle und Tradition; eine wissenschaftlich belegte Heilwirkung ist daraus nicht abzuleiten.'
          : animal
            ? '$name kann als Naturfund beziehungsweise Anschauungs- oder Sammlungsobjekt dokumentiert werden. Kulturelle Bedeutungen sind regional verschieden; Herkunft und Schutzstatus haben Vorrang.'
            : name=='Bienenwachs'||name=='Sojawachs'
              ? '$name wird vor allem als Werkstoff für Kerzen, Wachsmischungen und dekorative Anwendungen genutzt. Die konkrete Eignung hängt von Qualität und Herstellerangaben ab.'
              : name=='Meersalz'
                ? 'Meersalz wird traditionell als Küchen- und Konservierungszutat sowie in manchen regionalen Bräuchen verwendet. Symbolische Bedeutungen sind keine naturwissenschaftlichen Wirkungen.'
                : 'Für $name gibt es regionale Anwendungen in Kräuter-, Garten-, Duft- oder Hauskultur. Konkrete Bräuche und Verwendungen unterscheiden sich; diese Angabe ist keine medizinische Empfehlung.';
      }
      if(!p.containsKey('pairings')) {
        p['pairings']=mineral
          ? 'Symbolische Stein-Kombinationen sind nicht einheitlich überliefert. Nach Härte, Spaltbarkeit und Oberflächenbeschaffenheit getrennt lagern; weiche oder empfindliche Stücke vor Kratzern schützen.'
          : animal
            ? 'Für Anschauung und Präsentation mit säurefreien Etiketten, Papier oder geeigneten Sammelboxen kombinierbar. Keine lebenden Tiere oder geschützten Arten entnehmen.'
            : name=='Bienenwachs'||name=='Sojawachs'
              ? 'Mit Docht und geeigneten, hitzebeständigen Gefäßen kombinieren. Duftöle, Farbstoffe und andere Wachse nur verwenden, wenn sie ausdrücklich für Kerzenherstellung geeignet sind; Herstellerdosierung beachten.'
              : name=='Meersalz'
                ? 'In Rezepturen nur mit ausdrücklich geeigneten trockenen Zutaten mischen. Feuchtigkeit fördert Verklumpung; Metalle können durch Salz korrodieren.'
                : 'Kombinationen richten sich nach Verwendungszweck und sicherer Bestimmung. Bei Duft- oder Räuchermischungen zunächst einzeln prüfen; nicht jede Pflanze ist zum Verbrennen, Verzehr oder zur Hautanwendung geeignet.';
      }
      if(!p.containsKey('care')) {
        p['care']=mineral
          ? 'Trocken und getrennt von härteren oder scharfkantigen Stücken lagern. Reinigung an Härte, Spaltbarkeit und möglicher Wasserempfindlichkeit ausrichten; keine unbekannten Chemikalien oder Ultraschallbäder verwenden.'
          : animal
            ? 'Trocken, kühl und vor direkter Sonne geschützt aufbewahren. Für Sammlungsstücke säurefreie Beschriftung und geschlossene, trockene Aufbewahrung nutzen; Fundort und Datum dokumentieren.'
            : name=='Bienenwachs'||name=='Sojawachs'
              ? 'Kühl, trocken und lichtgeschützt lagern. Vor Staub, Wärmequellen und starken Temperaturschwankungen schützen; Rohstoff- und Chargenangaben aufbewahren.'
              : name=='Meersalz'
                ? 'Luftdicht und trocken lagern, damit es keine Feuchtigkeit aufnimmt. Saubere, trockene Entnahmegeräte verwenden.'
                : 'Pflanzenteile nur sicher bestimmt und unbelastet sammeln. Dünn ausgebreitet luftig und schattig trocknen; vollständig trocken, dunkel und luftdicht lagern. Bei Schimmel, Feuchtigkeit oder auffälligem Geruch entsorgen.';
      }
      if(!p.containsKey('charging')) {
        p['charging']=mineral
          ? 'Wenn du mit symbolischen Bedeutungen arbeitest, genügt eine persönliche Widmung oder stille Betrachtung. Wasser, Salz, Sonne und Rauch sind nicht für jedes Mineral geeignet und können Oberflächen beschädigen.'
          : 'Eine energetische Aufladung ist für dieses Naturmaterial nicht wissenschaftlich belegt und sachlich nicht erforderlich. Eine persönliche symbolische Widmung ist möglich; aufwendige Wasser-, Salz- oder Rauchrituale vermeiden.';
      }
      if(!p.containsKey('wearing')) {
        p['wearing']=mineral
          ? 'Als Schmuck oder Handschmeichler nur verwenden, wenn Oberfläche, Kanten und Fassung unbeschädigt sind. Rohstaub nicht einatmen und unbekannte Minerale nicht schleifen.'
          : animal
            ? 'Als Fundstück besser in einer geschützten Vitrine oder Sammelbox aufbewahren. Bei Federn und Schalen Herkunft, Artenschutz und Hygiene beachten; nicht an lebenden Tieren entnehmen.'
            : name=='Bienenwachs'||name=='Sojawachs'||name=='Meersalz'
              ? 'Nicht als Schmuck- oder Hautpflegeprodukt zweckentfremden. Nur für die vorgesehene Anwendung und nach Produkt- beziehungsweise Herstellerhinweisen verwenden.'
              : 'Für Duftbeutel, Dekoration oder geeignete Bastelarbeiten kann vollständig getrocknetes Pflanzenmaterial verwendet werden. Nicht ohne gesonderte Prüfung auf die Haut geben, einnehmen oder verräuchern.';
      }
      result[name]=p;
    }
    return result;
  }

  /// Category-specific practical guides. Symbolic practices are explicitly
  /// separated from material-science and health claims.
  static final Map<String, Map<String, String>> practiceGuides = {
    'Palo Santo (Bursera graveolens)': {
      'botanical_name':'Bursera graveolens (Kunth) Triana & Planch.',
      'properties':'Aromatisches Holz eines Baumes aus der Familie der Balsambaumgewächse. Handelsware muss aus legaler, nachvollziehbarer Quelle stammen.',
      'body':'Naturkundliche Lehrtafel: Baum, gefiederte Blätter, kleine Blüten und Frucht; Holz mit heller bis goldbrauner Oberfläche. Für eine echte botanische Tafel nach Bursera graveolens suchen.',
      'traditional_uses':'In Teilen Südamerikas wird das aromatische Holz traditionell verräuchert. In moderner spiritueller Praxis wird der Duft teils mit Reinigung, Neubeginn und Zentrierung verbunden. Das sind kulturelle bzw. persönliche Bedeutungen, keine nachgewiesenen Wirkungen.',
      'pairings':'Duftlich sparsam mit Weihrauch oder Zedernholz kombinieren. Zunächst einzeln testen; nicht mit unbekannten Hölzern oder Duftölen tränken.',
      'care':'Trocken, dunkel und gut belüftet lagern. Nur naturbelassenes, ausdrücklich zum Räuchern bestimmtes Holz aus legaler, nachhaltiger Quelle verwenden.',
      'charging':'Keine energetische Aufladung erforderlich. Eine persönliche Widmung oder kurze Meditation ist als symbolische Praxis möglich.',
      'wearing':'Nicht auf der Haut anwenden oder einnehmen. Beim Verräuchern nur kleine Mengen verwenden und Rauch nicht direkt einatmen.',
      'safety':'Nur legal gehandeltes, korrekt bestimmtes Räucherholz. Rauch kann Atemwege reizen; bei Asthma, Atemwegserkrankungen, Schwangerschaft, Kindern oder Haustieren besser auf Rauch verzichten. Nie unbeaufsichtigt glimmen lassen.'
    },
    'Weißer Salbei (Salvia apiana)': {
      'botanical_name':'Salvia apiana Jeps.',
      'properties':'Immergrüner, aromatischer Strauch aus Kalifornien und Baja California mit silbrig behaarten Blättern und weißen Blüten.',
      'body':'Botanische Lehrtafel: Verholzter Strauch, silbrig behaarte gegenständige Blätter und Blütenstände mit Lippenblüten. Nicht mit europäischem Echtem Salbei gleichsetzen.',
      'traditional_uses':'Salvia apiana hat spezifische kulturelle Bedeutung in indigenen Gemeinschaften Nordamerikas. Pauschale Internet-Zuschreibungen wie „universelle Reinigung“ verkürzen diese Traditionen. Moderne persönliche Nutzung sollte respektvoll und herkunftsbewusst erfolgen.',
      'pairings':'Für Duftversuche eher einzeln oder mit wenig Zedernholz testen. Nicht automatisch mit jedem Salbei oder jeder Räuchermischung gleichsetzen.',
      'care':'Trocken, dunkel und luftdicht lagern; nur kleine Mengen entnehmen.',
      'charging':'Keine Aufladung erforderlich. Spirituelle Bedeutung ist kulturell gebunden und nicht als allgemeingültige Methode darzustellen.',
      'wearing':'Nicht einnehmen oder auf die Haut auftragen. Nur als ausdrücklich geeignetes Räucherwerk verwenden.',
      'safety':'Rauchbelastung vermeiden, gut lüften und niemals in der Nähe von Kindern, Haustieren oder leicht entzündlichen Materialien glimmen lassen. Herkunft und nachhaltigen Handel prüfen.'
    },
    'Wacholderholz zum Räuchern': {
      'botanical_name':'Juniperus communis L. (Wacholder)',
      'properties':'Immergrüner Nadelstrauch bzw. kleiner Baum; aromatisches Holz und Nadeln. Wacholderbeeren sind botanisch fleischige Zapfen.',
      'body':'Botanische Lehrtafel: Immergrüner Wacholder mit nadelförmigen Blättern in Quirlen, kleinen Zapfen und blauschwarzen reifen Beerenzapfen.',
      'traditional_uses':'Wacholderzweige und -holz wurden in verschiedenen europäischen Regionen in Haus- und Brauchtumsräucherungen verwendet. Regional werden Schutz, Übergang und Reinigung damit verbunden; Bedeutungen variieren.',
      'pairings':'Duftlich kräftig; mit wenig Weihrauch, Rosmarin oder Fichtenharz kombinierbar. Erst kleine Einzelproben durchführen.',
      'care':'Vollständig trocken, dunkel und luftig lagern. Nur unbehandeltes, sicher bestimmtes Holz verwenden.',
      'charging':'Keine Aufladung nötig; symbolische Widmung möglich.',
      'wearing':'Nicht einnehmen oder als Hautmittel verwenden. Rauch nicht direkt inhalieren.',
      'safety':'Nicht mit giftigen oder unbekannten Wacholderarten verwechseln. Rauch kann reizen. Keine lackierten, behandelten oder schimmeligen Hölzer verbrennen.'
    },
    'Dammarharz': {
      'botanical_name':'Dammar (verschiedene Dipterocarpaceae-Arten)',
      'properties':'Helles bis gelbliches Pflanzenharz aus tropischen Bäumen; Handelsnamen können unterschiedliche botanische Quellen umfassen.',
      'body':'Material-Lehrtafel: Harzstücke, Harzfluss am Stamm und botanische Herkunft der jeweiligen Dammar-Art getrennt darstellen. Handelsname allein bestimmt die Art nicht.',
      'traditional_uses':'Dammar wird als Räucherharz und historisch auch als Lackrohstoff genutzt. In moderner Räucherfolklore wird es teils mit Licht, Klarheit und Aufhellung verbunden; diese Zuordnungen sind symbolisch und nicht einheitlich.',
      'pairings':'Mit Weihrauch oder milden Hölzern in kleinen Anteilen testen. Auf dem Sieb kann Dammar weich werden und kleben; geeignete Räucherfolie bzw. Sand nach Geräteanleitung verwenden. Auf Kohle nur winzige Mengen.',
      'care':'Kühl, trocken und dicht verschlossen lagern; vor Wärme schützen.',
      'charging':'Keine sachliche Aufladung nötig. Eine persönliche Intention ist symbolisch möglich.',
      'wearing':'Nicht auf Haut geben oder einnehmen. Nur Räucherqualität nutzen.',
      'safety':'Harz kann schmelzen und stark erhitzen; Tropfen können Sieb und Gefäß verschmutzen. Hitzebeständige Geräte verwenden, kleine Mengen, gute Lüftung, nie unbeaufsichtigt.'
    },
    'Benzoe (Styrax-Harz)': {
      'botanical_name':'Styrax-Arten, Handelsware botanisch je nach Herkunft prüfen',
      'properties':'Aromatisches Balsamharz, meist in bernsteinfarbenen bis braunen Stücken oder als Granulat.',
      'body':'Material-Lehrtafel: Harzfluss, Rindenansicht und getrocknete Harzstücke; die konkrete Styrax-Art muss anhand der Herkunft angegeben werden.',
      'traditional_uses':'Benzoe wird als Räucherstoff und Duftrohstoff verwendet. In moderner Räucherfolklore wird es häufig mit Wärme, Geborgenheit und Harmonie verbunden; symbolische Deutung, keine belegte Wirkung.',
      'pairings':'Duftlich mit Weihrauch, Myrrhe, Vanille- oder Zimtnoten kombinierbar. Auf dem Sieb sehr sparsam dosieren; Harz kann schmelzen und kleben.',
      'care':'Trocken, kühl, dunkel und luftdicht lagern.',
      'charging':'Keine Aufladung erforderlich; persönliche Widmung möglich.',
      'wearing':'Nicht unverdünnt auf die Haut geben oder einnehmen.',
      'safety':'Nur Räucherqualität verwenden. Harzrauch kann reizen; gut lüften, kleine Mengen, Abstand zu Kindern und Tieren und nie unbeaufsichtigt erhitzen.'
    },
    'Amethyst': {
      'charging':'Energetische Aufladung ist eine spirituelle bzw. persönliche Praxis, keine messbare mineralogische Eigenschaft. Sanfte Möglichkeiten: über Nacht ins indirekte Mondlicht legen, auf eine saubere trockene Naturunterlage stellen oder mit einer persönlichen Intention verbinden. Direkte Sonne kann Amethyst ausbleichen. Kein Salzbad; Wasser nur bei sicher bestimmtem, stabilem und unbehandeltem Stück kurz und ohne Metallfassung – im Zweifel trocken reinigen.',
      'care':'Mit weichem Pinsel oder trockenem Tuch reinigen. Vor längerer direkter Sonne, starken Temperaturwechseln, Säuren und Stößen schützen.',
      'traditional_uses':'In moderner Steinfolklore wird Amethyst häufig mit Ruhe, Besonnenheit und Klarheit verbunden. Diese Bedeutungen sind symbolisch; eine medizinische oder energetische Wirkung ist nicht wissenschaftlich nachgewiesen.',
      'pairings':'Symbolische Kombinationen mit Bergkristall oder Rosenquarz sind in moderner Praxis verbreitet, aber nicht verbindlich. Physisch getrennt von härteren bzw. scharfkantigen Mineralen lagern.'
    },
    'Bergkristall': {
      'charging':'In moderner Steinpraxis wird Bergkristall häufig mit Mondlicht, einer trockenen Naturunterlage oder einer bewussten Intention aufgeladen. Das ist ein symbolisches Ritual, keine wissenschaftlich messbare Energieübertragung. Wasser ist bei stabilem, unbehandeltem Quarz meist materialtechnisch möglich, aber für Schmuckfassungen und unbekannte Einschlüsse nicht pauschal empfehlen.',
      'care':'Mit weichem Tuch reinigen; bei sicherem, unbehandeltem Quarz kurz lauwarm abspülen und vollständig trocknen. Vor Stößen und Kratzern schützen.',
      'traditional_uses':'Moderne Steinfolklore verbindet Bergkristall oft mit Klarheit und Verstärkung von Absichten. Das ist eine kulturelle Zuschreibung, keine nachgewiesene Wirkung.',
      'pairings':'In symbolischer Praxis häufig mit Amethyst oder Rosenquarz kombiniert. Keine belegten energetischen Unverträglichkeiten; physische Härte und Kratzschutz beachten.'
    },
    'Rosenquarz': {
      'charging':'Sanfte symbolische Methoden: indirektes Mondlicht, trockene Erde in einem Schälchen oder eine persönliche Widmung. Längere direkte Sonne vermeiden, da die Farbe verblassen kann. Erde nur trocken und sauber, anschließend mit weichem Pinsel entfernen. Wasser ist bei Rohsteinen, Rissen oder Fassungen nicht pauschal zu empfehlen.',
      'care':'Trocken mit weichem Tuch oder Pinsel reinigen. Vor Sonne, Säuren und Stößen schützen.',
      'traditional_uses':'In moderner Steinfolklore wird Rosenquarz mit Zuneigung, Selbstfürsorge und Harmonie verbunden; nicht wissenschaftlich belegt.',
      'pairings':'Symbolisch häufig mit Amethyst oder Bergkristall kombiniert. Keine gesicherten energetischen Konflikte.'
    },
    'Hämatit': {
      'charging':'Hämatit wird in manchen modernen Steintraditionen als Entlade- oder Erdungsstein neben andere Steine gelegt. Als Aufladung für Hämatit selbst eignen sich symbolisch eine trockene Naturunterlage, Mondlicht oder eine persönliche Intention. Nicht ins Wasser legen: Feuchtigkeit kann bei manchen Stücken Rost bzw. Oberflächenveränderungen fördern. Kein Salzbad.',
      'care':'Trocken mit weichem Tuch reinigen und trocken lagern. Vor Feuchtigkeit, Säuren und Kratzern schützen; beschichtete Trommelsteine besonders schonend behandeln.',
      'traditional_uses':'Moderne Steinfolklore verbindet Hämatit mit Erdung, Standfestigkeit und Abgrenzung. Das sind symbolische Bedeutungen, keine nachgewiesenen Wirkungen.',
      'pairings':'In moderner Praxis wird Hämatit teils als Begleitstein zum symbolischen Entladen anderer Steine genutzt. Keine wissenschaftlich belegte Energieübertragung; physisch getrennt lagern, da polierte Oberflächen kratzen können.'
    },
    'Selenit': {
      'charging':'Für Selenit nur trockene, sanfte symbolische Methoden nutzen: Mondlicht an einem trockenen Ort, Klang oder eine persönliche Widmung. Niemals Wasser, Salz oder feuchte Erde verwenden: Gips ist weich und wasserempfindlich.',
      'care':'Nur trocken mit sehr weichem Tuch oder Pinsel abstauben. Nicht wässern, nicht einweichen, nicht mit Reinigungsmitteln behandeln.',
      'traditional_uses':'In moderner Steinfolklore wird Selenit mit Klarheit und Ruhe verbunden; diese Zuordnungen sind symbolisch und nicht wissenschaftlich belegt.',
      'pairings':'Als Ablagefläche für andere Steine nur nutzen, wenn die Oberfläche glatt und stabil ist; Selenit ist weich und kann leicht verkratzen.'
    },
    'Pyrit': {
      'charging':'Symbolisch eignen sich trockene Methoden wie Mondlicht oder eine persönliche Intention. Kein Wasser, Salz oder feuchte Erde: Pyrit kann unter Feuchtigkeit oxidieren und sich verändern.',
      'care':'Trocken und möglichst luftfeuchtearm lagern. Mit weichem Pinsel abstauben; keine Säuren, Wasserbäder oder Ultraschall.',
      'traditional_uses':'Moderne Steinfolklore verbindet Pyrit gelegentlich mit Tatkraft und Wohlstand; symbolische Überlieferung, keine nachgewiesene Wirkung.',
      'pairings':'Symbolische Kombinationen sind individuell. Physisch trocken und getrennt von empfindlichen Mineralien lagern.'
    },
    'Fluorit': {
      'charging':'Symbolisch Mondlicht oder eine persönliche Widmung wählen. Direkte Sonne kann Farben ausbleichen; keine Salz- oder langen Wasserbäder. Bei unbekannter Oberfläche trocken bleiben.',
      'care':'Sehr schonend mit weichem Tuch reinigen. Fluorit ist relativ weich und spaltbar; vor Stößen, Kratzern und Hitze schützen.',
      'traditional_uses':'In moderner Steinfolklore mit Konzentration und Ordnung verbunden; nicht wissenschaftlich belegt.',
      'pairings':'Symbolisch oft mit Bergkristall kombiniert. Wegen der geringeren Härte getrennt von Quarz und harten Schmucksteinen lagern.'
    },
    'Schwarzer Turmalin': {
      'charging':'Symbolische Aufladung mit Mondlicht, trockener Erde in einem Schälchen oder persönlicher Intention. Kein Salzbad und bei Rohstücken, Rissen oder unbekannter Behandlung besser kein Wasser.',
      'care':'Mit weichem Pinsel oder Tuch trocken reinigen; vor harten Stößen und scharfkantigen Mineralen schützen.',
      'traditional_uses':'In moderner Steinfolklore häufig mit Schutz und Abgrenzung verbunden; keine wissenschaftlich nachgewiesene Wirkung.',
      'pairings':'Symbolisch mit Bergkristall oder Hämatit kombiniert; keine gesicherten energetischen Unverträglichkeiten.'
    },
  };


  static final Map<String, Map<String, String>> practiceGuides = {
    'Mondwasser': {
      'properties':'Wasser, das während einer Mondphase bewusst im Freien oder am Fenster platziert wird. Es gibt keine naturwissenschaftlich nachgewiesene Veränderung durch Mondlicht.',
      'body':'Wissenskarte Wasserbrauch: Mondphase, Datum, Wetter, Gefäß und Standort dokumentieren. Mondlicht muss das Gefäß nicht direkt treffen.',
      'traditional_uses':'In moderner Hexen- und Ritualpraxis wird Mondwasser je nach Phase mit Reflexion, Neubeginn, Loslassen oder Vollendung verbunden. Diese Bedeutungen sind moderne bzw. traditionsabhängige Symbolik. Herstellung: Trinkwasserqualität in ein sauberes, verschließbares Gefäß füllen. Beschriften mit Datum und gewünschter Symbolik. Für einige Stunden an einen sicheren Platz im Mondlicht stellen; anschließend sofort verschließen. Verwendung: ausschließlich als symbolisches Ritualwasser, etwa für einen Platz auf dem Altar oder zum Befeuchten eines Gegenstands, nicht als Heilmittel.',
      'pairings':'Vollmondwasser wird modern oft mit Vollendung und Klarheit, Neumondwasser mit Neubeginn verbunden. Phasenzuordnungen sind nicht einheitlich.',
      'care':'Wenn es Trinkwasser bleibt: hygienisch arbeiten, kühl lagern und zeitnah verbrauchen. Wasser, das offen im Freien stand, nicht trinken oder für Kosmetik verwenden.',
      'safety':'Kein Wasser aus Pfützen, Dachrinnen oder ungeschützten Gefäßen trinken. Nicht für Augen, Wunden, Inhalation oder Lebensmittel verwenden, wenn es draußen stand.'
    },
    'Vollmondwasser': {
      'properties':'Eine Form von Mondwasser, das während des Vollmonds angesetzt wird. Der Mond verleiht dem Wasser keine nachgewiesene besondere physikalische oder medizinische Eigenschaft.',
      'body':'Dokumentiere Datum, Mondphase, Wetter und Gefäß. Ein geschützter Fensterplatz genügt als symbolischer Fokus.',
      'traditional_uses':'In moderner Ritualfolklore mit Fülle, Sichtbarkeit, Dankbarkeit und Abschluss verbunden. Herstellung: sauberes Trinkwasser in ein sauberes Glas füllen, beschriften und abends an einen geschützten Platz stellen. Nach der gewünschten Zeit verschließen und kühl lagern.',
      'pairings':'Symbolisch mit Dankbarkeits-, Ernte- oder Abschlussritualen kombinierbar. Bedeutungen variieren zwischen Traditionen.',
      'care':'Nur hygienisch angesetztes Wasser kühl und kurzzeitig lagern. Für längere Aufbewahrung nicht als Trink- oder Hautwasser behandeln.',
      'safety':'Nicht trinken, wenn Insekten, Staub, Regen oder andere Verunreinigungen hineingelangt sind. Keine ätherischen Öle oder Pflanzen hineinmischen, wenn es aufbewahrt wird.'
    },
    'Neumondwasser': {
      'properties':'Symbolisch während des Neumonds angesetztes Wasser; keine nachgewiesene energetische Veränderung.',
      'body':'Wasserbrauch-Karte mit Datum, Mondphase, Intention und Aufbewahrung.',
      'traditional_uses':'Moderne Zuordnungen: Neubeginn, Planung, innere Ausrichtung. Herstellung: sauberes Trinkwasser in geschlossenem oder abgedecktem Gefäß an einem geschützten Ort während der Neumondnacht bereitstellen. Die Symbolik entsteht durch die persönliche Handlung.',
      'pairings':'Mit Journaling, Zielsetzung und Beginn eines Vorhabens kombinierbar.',
      'care':'Kühl und sauber lagern; zeitnah verwenden.',
      'safety':'Nicht als medizinisches oder kosmetisches Spezialwasser ausgeben. Nicht verunreinigtes Außenwasser trinken.'
    },
    'Sonnenwasser': {
      'properties':'Wasser, das bewusst im Sonnenlicht platziert wird. Direkte Sonne kann Gefäße erwärmen und bei langer Standzeit Keimwachstum begünstigen.',
      'body':'Dokumentiere Standort, Dauer, Gefäß und Temperatur; keine besondere stoffliche Wirkung behaupten.',
      'traditional_uses':'Moderne Ritualpraxis verbindet Sonnenwasser teils mit Vitalität, Mut und Aktivität. Herstellung als Symbolhandlung: sauberes Wasser in ein sauberes, hitzebeständiges, abgedecktes Gefäß stellen und kurze Zeit im indirekten oder milden Sonnenlicht platzieren.',
      'pairings':'Symbolisch für Tagesbeginn, Motivation und Neubeginn genutzt.',
      'care':'Nicht stundenlang in Wärme stehen lassen. Kühl lagern und zeitnah verwenden.',
      'safety':'Nicht mit UV-Desinfektion verwechseln. Sonnenlicht macht unsicheres Wasser nicht automatisch trinkbar. Keine dunklen oder verschlossenen Glasflaschen in praller Hitze stehen lassen.'
    },
    'Regenwasser': {
      'properties':'Niederschlagswasser, dessen Qualität von Dach, Luft, Sammelgefäß und Umgebung abhängt.',
      'body':'Dokumentiere Sammelort, Datum, Wetter und mögliche Dach- oder Metallkontakte.',
      'traditional_uses':'In Volksbräuchen und moderner Ritualpraxis wird Regenwasser regional mit Erneuerung, Wachstum oder Reinigung verbunden. Herstellung: sauberes Sammelgefäß direkt während eines sauberen Regens aufstellen; nicht von Dachflächen oder Straßen sammeln.',
      'pairings':'Symbolisch für Wachstums- und Erneuerungsrituale; nicht mit Trinkwasser verwechseln.',
      'care':'In sauberem, beschriftetem Gefäß verschlossen und getrennt von Trinkwasser lagern; für Pflanzen zeitnah nutzen.',
      'safety':'Nicht trinken, nicht auf Haut oder Wunden geben. Regenwasser kann Mikroorganismen, Schadstoffe und Vogelkot enthalten.'
    },
    'Sturmwasser': {
      'properties':'Umgangssprachliche Bezeichnung für während eines Sturms gesammeltes Regenwasser. Es ist keine eigene Wasserqualität und kann besonders stark verunreinigt sein.',
      'body':'Wasserbrauch-Karte: Wetterereignis, Sammelort und Datum festhalten; niemals bei Gewitter im Freien sammeln.',
      'traditional_uses':'In moderner Ritualsymbolik teils mit Umbruch, Kraft, Loslassen und Veränderung verbunden. Herstellung nur sicher: nach dem Sturm sauberes Gefäß im späteren Regen aufstellen oder bereits vorhandenes Regenwasser symbolisch als Sturmwasser widmen. Nicht während Blitz, Starkwind oder Überschwemmung hinausgehen.',
      'pairings':'Symbolisch für Übergangs- und Veränderungsrituale; nicht für Trink-, Haut- oder Pflanzenanwendungen mit essbaren Pflanzen empfehlen.',
      'care':'Als reines Symbolwasser kennzeichnen und getrennt von Trinkwasser aufbewahren.',
      'safety':'Sturmfluten, Dachabläufe und Überschwemmungswasser niemals sammeln oder verwenden. Nicht trinken oder auf Haut geben.'
    },
    'Gewitterwasser': {
      'properties':'Regenwasser, das zeitlich einem Gewitter zugeordnet wird; keine nachgewiesene besondere Zusammensetzung.',
      'body':'Wasserbrauch-Karte mit Datum und Wetterdokumentation.',
      'traditional_uses':'Moderne symbolische Zuordnungen umfassen plötzliche Veränderung, Entladung und Durchbruch. Nie während eines Gewitters draußen sammeln; nach Ende des Ereignisses nur unter sicheren Bedingungen.',
      'pairings':'Symbolisch für Loslassen und Wandel; als nicht trinkbares Ritualobjekt kennzeichnen.',
      'care':'Sauberes, verschlossenes Gefäß nutzen; nicht offen im Freien stehen lassen.',
      'safety':'Niemals bei Blitz oder Starkwind sammeln. Kein Wasser von Straßen, Dächern oder Überschwemmungsflächen verwenden.'
    },
    'Quellwasser': {
      'properties':'Natürlich austretendes Grundwasser. Klarheit und guter Geschmack beweisen keine Trinkwasserqualität.',
      'body':'Dokumentiere Quelle, Datum und gegebenenfalls offizielle Wasseranalyse.',
      'traditional_uses':'Quellwasser hat in vielen Regionen symbolische Bedeutung für Ursprung, Lebenskraft und Reinigung. Herstellung: nur aus einer offiziell als Trinkwasser ausgewiesenen Quelle entnehmen; ansonsten als nicht trinkbares Naturwasser kennzeichnen.',
      'pairings':'Symbolisch für Neubeginn und Reinigung; nicht mit Heilversprechen verbinden.',
      'care':'Nur in sauberen Lebensmittelgefäßen transportieren und kühl lagern.',
      'safety':'Ungeprüftes Quellwasser nicht trinken oder für Kosmetik verwenden. Keime und Umweltbelastungen sind nicht sichtbar.'
    },
    'Meerwasser': {
      'properties':'Salzhaltiges Wasser mit gelösten Mineralien und möglichen Mikroorganismen bzw. Schadstoffen.',
      'body':'Wasserbrauch-Karte: Küstenort, Datum und Sammelbedingungen festhalten.',
      'traditional_uses':'In verschiedenen Küstenkulturen und modernen Ritualpraktiken symbolisch mit Grenzen, Übergängen und Reinigung verbunden. Herstellung: nur sauberes Wasser aus legal zugänglichem Bereich sammeln, fern von Häfen, Abflüssen und Badeverboten; ausdrücklich als nicht trinkbar kennzeichnen.',
      'pairings':'Symbolisch mit Schutz- und Übergangsritualen kombiniert; Salz kann Metalle und Oberflächen angreifen.',
      'care':'Dicht verschlossen, klar beschriftet und außerhalb der Reichweite von Kindern lagern.',
      'safety':'Nicht trinken, nicht in Augen oder Wunden bringen, nicht für Hautpflege verwenden. Nicht an belasteten Küsten oder Häfen sammeln.'
    },
    'Schneewasser': {
      'properties':'Geschmolzener Schnee kann Staub, Mikroorganismen und Luftschadstoffe enthalten.',
      'body':'Wasserbrauch-Karte: nur frisch gefallenen Schnee fern von Straßen und Dächern dokumentieren.',
      'traditional_uses':'Moderne Symbolik verbindet Schnee teils mit Stille, Bewahrung und Ruhe. Herstellung: Schnee nur als Anschauungs- oder symbolisches Material in sauberem Gefäß schmelzen lassen; nicht als Trinkwasser aufbereiten.',
      'pairings':'Symbolisch für Ruhe und Bewahrung.',
      'care':'Als nicht trinkbares Ritualwasser kennzeichnen und nicht lange lagern.',
      'safety':'Nicht trinken und nicht auf Haut oder Wunden geben. Schnee kann Schadstoffe und Keime enthalten.'
    },
    'Olivenöl als Trägeröl': {
      'properties':'Pflanzliches fettes Öl, das als Träger für einfache Ölauszüge dienen kann. Lebensmittelqualität ist nicht automatisch für Kosmetik oder Duftmischungen geeignet.',
      'body':'Öl-Lehrtafel: Frucht, Kern und Ölgewinnung; kaltgepresstes Olivenöl ist vergleichsweise oxidationsstabil, hat aber Eigengeruch.',
      'traditional_uses':'Olivenöl wird in mediterranen Kulturen als Speise-, Pflege- und symbolisches Salbungsöl verwendet. Für einen einfachen Kräuterauszug nur vollständig trockene Kräuter verwenden: sauberes, vollständig trockenes Glas füllen, mit Öl bedecken, Kräuter stets unter Öl halten, kühl und dunkel ziehen lassen, regelmäßig kontrollieren, sauber filtrieren und beschriften.',
      'pairings':'Für Duftöle nur hautgeeignete Rohstoffe und fachlich sichere Verdünnungen nutzen. Keine frischen, wasserhaltigen Kräuter in Öl einlegen.',
      'care':'Kühl, dunkel und luftdicht lagern. Bei Trübung, Gasbildung, Schimmel oder ranzigem Geruch entsorgen.',
      'safety':'Knoblauch- oder frische Kräuter in Öl können bei falscher Lagerung Botulismusrisiken erzeugen. Hausgemachte Ölauszüge nicht ungekühlt lagern oder als Lebensmittel empfehlen.'
    },
    'Jojobaöl als Trägeröl': {
      'properties':'Flüssiges Wachs aus den Samen von Simmondsia chinensis, kein klassisches triglyceridisches Pflanzenöl; relativ oxidationsstabil.',
      'body':'Öl-Lehrtafel: Jojobastrauch, Samen und goldgelbes Wachsöl.',
      'traditional_uses':'Wird vor allem als kosmetisches Trägeröl verwendet. Für einen einfachen äußerlichen Auszug ausschließlich vollständig trockene, sichere Pflanzen und saubere Geräte verwenden; kleine Testmenge ansetzen, filtrieren und klar beschriften.',
      'pairings':'Kann als Basis für hautgeeignete Duftmischungen dienen; ätherische Öle nur fachgerecht verdünnt und nach Sicherheitsdaten einsetzen.',
      'care':'Kühl, dunkel und dicht verschlossen lagern.',
      'safety':'Nicht einnehmen. Ätherische Öle nicht unverdünnt auftragen; vorher Verträglichkeit und Allergien berücksichtigen.'
    },
    'Mandelöl als Trägeröl': {
      'properties':'Fettes Pflanzenöl aus Mandeln, häufig kosmetisch verwendet.',
      'body':'Öl-Lehrtafel: Mandelbaum, Steinfrucht und Samen.',
      'traditional_uses':'Wird in Kosmetik und Massageprodukten als Trägeröl eingesetzt. Für einfache Mazerate nur vollständig trockene Kräuter, saubere Geräte und kleine Ansätze verwenden.',
      'pairings':'Mit hautgeeigneten Duftstoffen nur nach fachgerechter Verdünnung kombinieren.',
      'care':'Kühl, dunkel und luftdicht lagern; Geruch regelmäßig prüfen.',
      'safety':'Kann bei Nussallergien problematisch sein. Nicht für Personen mit entsprechender Allergie verwenden; nicht einnehmen.'
    },
    'Kräuteröl-Mazerat': {
      'properties':'Ölauszug, bei dem fettlösliche Pflanzenbestandteile in ein Trägeröl übergehen. Nicht mit ätherischem Öl oder Tinktur verwechseln.',
      'body':'Anleitungstafel: vollständig trockene Kräuter, sauberes trockenes Glas, Trägeröl, Filter und dunkle Flasche.',
      'traditional_uses':'Grundmethode: Kräuter sicher bestimmen und vollständig trocknen. Glas und Geräte reinigen und vollständig trocknen. Kräuter locker einfüllen, mit geeignetem Trägeröl vollständig bedecken, beschriften und kühl/dunkel ziehen lassen. Regelmäßig prüfen, ob alles bedeckt bleibt. Danach sauber filtrieren und in dunkle Flasche füllen. Das Ergebnis ist ein äußerlicher Ölauszug, kein Arzneimittel.',
      'pairings':'Nur Pflanzen verwenden, deren äußerliche Anwendung sicher und gut dokumentiert ist. Frische, feuchte Pflanzenteile vermeiden.',
      'care':'Kleine Mengen ansetzen, kühl und dunkel lagern. Bei Schimmel, Gas, Trübung oder ungewöhnlichem Geruch vollständig entsorgen.',
      'safety':'Wasser in Öl begünstigt mikrobielles Wachstum. Nicht für Lebensmittel, offene Wunden oder Augen verwenden. Haltbarkeit nicht pauschal versprechen; bei Unsicherheit entsorgen.'
    },
    'Lavendelöl-Mazerat': {
      'properties':'Ölauszug aus vollständig getrockneten Lavendelblüten in einem geeigneten Trägeröl.',
      'body':'Anleitung: trockene Lavendelblüten, Trägeröl, sauberes trockenes Glas, Filter und dunkle Flasche.',
      'traditional_uses':'Nur vollständig trockene, korrekt bestimmte Lavendelblüten verwenden. In ein sauberes, trockenes Glas geben, mit Trägeröl bedecken, beschriften und kühl/dunkel ziehen lassen. Regelmäßig kontrollieren, dann filtrieren und äußerlich nur auf intakter Haut nach Verträglichkeitstest verwenden.',
      'pairings':'Duftlich mit Rose oder Rosmarin kombinierbar; keine ätherischen Öle zusätzlich ohne sichere Verdünnungskenntnis zugeben.',
      'care':'Kleine Menge herstellen, dunkel und kühl lagern; bei Veränderungen entsorgen.',
      'safety':'Nicht einnehmen, nicht in Augen oder Schleimhäute bringen. Allergische Reaktionen möglich.'
    },
    'Ringelblumenöl-Mazerat': {
      'properties':'Ölauszug aus vollständig getrockneten Ringelblumenblüten.',
      'body':'Anleitungstafel: Calendula-Blüten, Trägeröl, trockenes Glas und Filter.',
      'traditional_uses':'Nur vollständig trockene Ringelblumenblüten verwenden. In sauberem trockenem Glas mit Trägeröl bedecken, beschriften, kühl und dunkel ziehen lassen, regelmäßig kontrollieren, danach sauber filtrieren. Traditionell als Ausgangsstoff für äußerliche Pflegeprodukte verwendet; keine Wundheilungszusage.',
      'pairings':'Nur mit hautgeeigneten, verträglichen Zutaten weiterverarbeiten. Für Salben braucht es eine separate hygienische Rezeptur.',
      'care':'Klein ansetzen, dunkel und kühl lagern; bei Schimmel, Gas oder ungewöhnlichem Geruch entsorgen.',
      'safety':'Korbblütler-Allergie beachten. Nicht auf offene Wunden oder entzündete Haut auftragen.'
    },
    'Rostiger Eisennagel': {
      'properties':'Korrodierter Eisengegenstand; Rost ist ein Gemisch aus Eisenoxiden und -hydroxiden. Alter, Beschichtung und Herkunft können unbekannt sein.',
      'body':'Materialtafel: Nagelkopf, Schaft, Spitze und Korrosionsschichten; Herkunft, Fundort und Zustand dokumentieren.',
      'traditional_uses':'In europäischer Volksmagie werden Eisenobjekte regional mit Abwehr, Schwelle und Schutz assoziiert. Ein rostiger Nagel kann als historisches Symbolobjekt dokumentiert werden; keine einheitliche Tradition.',
      'pairings':'In symbolischer Praxis mit Schutz- oder Grenzmarkierungen beschrieben. Nur als unbewegliches Anschauungsobjekt in einem geschlossenen Behälter aufbewahren.',
      'care':'Trocken, separat und kindersicher lagern. Nicht reinigen oder abschleifen, wenn Herkunft oder mögliche Altbeschichtung unbekannt ist.',
      'safety':'Nicht in Haut, Lebensmittel, Kerzen, Trinkwasser oder Räucherwerk geben. Rostige Nägel bergen Stich-, Schnitt- und Kontaminationsrisiken; Fundstücke nicht ohne Schutz handhaben.'
    },
    'Sargnagel (historischer Fund)': {
      'properties':'Historische Bezeichnung für einen Nagel, der möglicherweise aus einem Sarg oder einer Bestattung stammt. Ohne gesicherte Provenienz ist die Zuordnung nicht beweisbar.',
      'body':'Fundobjekt-Tafel: Form, Material, Korrosion, Fundkontext und Provenienz dokumentieren; keine Herkunft aus Aussehen ableiten.',
      'traditional_uses':'In populärer moderner Hexenfolklore wird der Begriff teils mit Bann, Endgültigkeit oder Schutz verbunden. Historische Verwendung und heutige Symbolik müssen getrennt werden; keine Anleitung zur Entnahme von Grabbeigaben.',
      'pairings':'Nur als dokumentiertes Symbolobjekt in geschlossener Vitrine. Keine Verwendung an Gräbern, Friedhöfen oder fremdem Eigentum.',
      'care':'Nicht eigenständig reinigen oder konservieren; Fundkontext dokumentieren und bei möglichem archäologischem Wert zuständige Stelle fragen.',
      'safety':'Keine Graböffnung, Entnahme oder Beschädigung von Bestattungen. Unbekannte alte Metalle können beschichtet oder kontaminiert sein; nicht in Haut, Gefäße oder Räuchermischungen einbringen.'
    },
    'Eigenes Blut (symbolischer Brauch)': {
      'properties':'Menschliches Blut ist potenziell infektiöses biologisches Material. Es ist kein notwendiger Bestandteil eines Rituals.',
      'body':'Sensible Materialkarte: Risiken, sichere Alternativen und hygienische Grenzen statt Sammel- oder Aufbewahrungsanleitung.',
      'traditional_uses':'Blut spielt in unterschiedlichen religiösen, historischen und folkloristischen Kontexten symbolische Rollen. Für persönliche Rituale kann die Symbolik durch rote Tinte, rote Fäden, Granatapfel oder andere sichere Ersatzzeichen dargestellt werden.',
      'pairings':'Keine Mischung mit Ölen, Wasser, Kräutern, Kosmetik, Kerzen oder Gegenständen, die andere berühren. Symbolische Alternativen sind rote Tinte, rotes Papier oder ein roter Faden.',
      'care':'Nicht sammeln oder aufbewahren. Bei Kontakt mit Blut Handschuhe verwenden und übliche Erste-Hilfe- und Hygieneregeln beachten.',
      'safety':'Keine Selbstverletzung und kein Blutentnehmen für Rituale. Blut kann Krankheitserreger übertragen; nicht einnehmen, nicht auftragen und nicht in Ritualgefäße geben.'
    },
    'Insekt nach Insektenspray-Kontakt': {
      'properties':'Mit Insektizid kontaminiertes Tier bzw. biologischer Abfall. Wirkstoff und Rückstände sind ohne Produktkenntnis nicht sicher einzuschätzen.',
      'body':'Sicherheitskarte: als kontaminierten Abfall behandeln; keine Lehrtafel zur rituellen Verarbeitung.',
      'traditional_uses':'Keine sichere rituelle oder handwerkliche Verwendung. Für symbolische Arbeit ein sauberes Foto, eine Zeichnung oder ein unkontaminiertes Fundstück verwenden.',
      'pairings':'Nicht mit Kräutern, Harzen, Ölen, Wasser, Kerzen, Spelljars oder anderen Ritualmaterialien kombinieren.',
      'care':'Nicht sammeln oder aufbewahren. Mit Einmalhandschuhen und geeignetem Hilfsmittel aufnehmen und nach Etikett des Insektizids sowie örtlichen Entsorgungsvorgaben entsorgen.',
      'safety':'Nicht mit bloßen Händen berühren, nicht verbrennen, nicht vergraben, nicht kompostieren und nicht in Gewässer geben. Kinder und Haustiere fernhalten; Produktetikett beachten.'
    },
    'Getrocknete Insekten (unbehandelt)': {
      'properties':'Natürlich verendete, trockene Insekten können als Anschauungs- oder Sammlungsobjekte dienen; Art und Herkunft sind oft unsicher.',
      'body':'Naturfund-Lehrtafel: Körperabschnitte, Flügel, Beine und Fühler nur anhand sicher bestimmter Art erläutern.',
      'traditional_uses':'Insekten haben je nach Kultur unterschiedliche Symboliken. Erst Art, Fundort und Schutzstatus bestimmen; keine pauschale Ritualbedeutung behaupten.',
      'pairings':'Für Anschauung in geschlossener, trockener Sammelbox mit säurefreiem Etikett. Nicht in Räucherwerk, Tee, Öle oder Hautprodukte geben.',
      'care':'Nur trockene, unbehandelte und legal gesammelte Exemplare in geschlossener Box aufbewahren.',
      'safety':'Keine Tiere absichtlich töten. Bei unbekannter Art, möglicher Gift- oder Pestizidbelastung nicht sammeln. Hände nach Kontakt waschen; geschützte Arten nicht entnehmen.'
    },
  };

  static Map<String, Map<String, String>> get allEntries =>
      {...entries, ...practiceGuides};


}

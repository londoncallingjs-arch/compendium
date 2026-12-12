part of '../../main.dart';

class KnowledgeEnrichmentPage extends StatefulWidget {
  final int entryId;
  final String entryTitle;
  final String category;
  const KnowledgeEnrichmentPage({
    super.key,
    required this.entryId,
    required this.entryTitle,
    required this.category,
  });

  @override
  State<KnowledgeEnrichmentPage> createState() => _KnowledgeEnrichmentPageState();
}

class _KnowledgeEnrichmentPageState extends State<KnowledgeEnrichmentPage> {
  late ResearchProfile profile = ResearchProfiles.suggest(
    widget.category, title: widget.entryTitle,
  );
  final term = TextEditingController();
  String language = 'Deutsch';
  bool searching = false;
  String error = '';
  int? activeRunId;
  List<Map<String, String>> results = [];
  Set<String> savedUrls = {};
  List<Map<String, Object?>> claims = [];
  List<Map<String, Object?>> history = [];

  @override
  void initState() {
    super.initState();
    term.text = [widget.entryTitle, widget.category]
        .where((value) => value.trim().isNotEmpty).join(' ');
    _loadSaved();
  }

  @override
  void dispose() {
    term.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final rows = await KnowledgeRepository.instance.claimsForEntry(widget.entryId);
    final runs = await KnowledgeRepository.instance.researchHistory(widget.entryId);
    if (!mounted) return;
    setState(() {
      claims = rows;
      history = runs;
    });
  }

  Future<void> _search() async {
    if (term.text.trim().isEmpty || searching) return;
    setState(() { searching = true; error = ''; results = []; });
    int? runId;
    try {
      runId = await KnowledgeRepository.instance.startResearchRun(
        entryId: widget.entryId,
        query: term.text.trim(),
        researchProfile: profile.id,
      );
      activeRunId = runId;
      final found = await ResearchService.searchProfile(
        term: term.text.trim(), profile: profile, language: language,
      );
      if (!mounted) return;
      setState(() => results = found);
      await KnowledgeRepository.instance.finishResearchRun(
        runId, status: 'completed',
        summary: '${found.length} Suchtreffer; davon ${found.where((r) => r['preferred_source'] == 'true').length} aus bevorzugten Fachquellen.',
      );
      if (found.isEmpty && mounted) {
        setState(() => error = 'Keine Treffer erhalten. Probiere einen präziseren Begriff.');
      }
    } catch (e) {
      if (runId != null) {
        try {
          await KnowledgeRepository.instance.finishResearchRun(
            runId, status: 'failed', error: e.toString(),
          );
        } catch (_) {}
      }
      if (mounted) setState(() => error = 'Recherche fehlgeschlagen: $e');
    } finally {
      activeRunId = null;
      if (mounted) {
        setState(() => searching = false);
        await _loadSaved();
      }
    }
  }

  String _claimType(Map<String, String> result) {
    if ((result['safety_flags'] ?? '').isNotEmpty) return 'safety';
    if (profile.id == 'folklore_symbolism') return 'symbolism';
    if (profile.id == 'plants_herbs') return 'botany';
    return 'traditional_use';
  }

  Future<void> _saveResult(Map<String, String> result) async {
    final url = result['url'] ?? '';
    if (url.isEmpty || savedUrls.contains(url)) return;
    try {
      final existing = await SourceRepository.instance.sourcesByUrl(url);
      int sourceId;
      if (existing.isNotEmpty) {
        sourceId = existing.first['id'] as int;
      } else {
        sourceId = await SourceRepository.instance.saveSource({
          'title': result['title'] ?? 'Recherchefund',
          'source_type': 'Webseite',
          'url': url,
          'tradition': profile.label,
          'locator': 'Automatische Recherche · Suchausschnitt',
          'notes': result['snippet'] ?? '',
          'original_text': result['snippet'] ?? '',
        });
      }
      final excerpt = (result['snippet'] ?? '').trim();
      final claimText = excerpt.isEmpty
          ? (result['title'] ?? '').trim()
          : excerpt;
      final flags = result['safety_flags'] ?? '';
      await KnowledgeRepository.instance.saveClaim(
        entryId: widget.entryId,
        claimType: _claimType(result),
        claimText: claimText,
        evidenceType: result['evidence_type'] ?? 'unclassified',
        confidence: result['confidence'] ?? 'limited',
        reviewStatus: 'needs_review',
        language: language == 'Deutsch' ? 'de' : 'en',
        contextNote: [
          'Profil: ${profile.label}',
          'Fundstelle: ${result['host'] ?? ''}',
          if (flags.isNotEmpty) 'Sicherheitsbegriffe erkannt: $flags',
          'Automatisch zugeordnet; vor Verwendung fachlich prüfen.',
        ].join(' · '),
        sourceIds: [sourceId],
      );
      if (!mounted) return;
      setState(() => savedUrls.add(url));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quelle und belegte Wissensaussage gespeichert.')),
      );
      await _loadSaved();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Speichern fehlgeschlagen: $e')),
      );
    }
  }

  Widget _panel(String title, String subtitle, IconData icon, List<Widget> children) =>
      Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [C.cardStart, C.cardEnd]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: C.gold.withValues(alpha: .4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: C.paleGold),
            const SizedBox(width: 9),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: C.paleGold, fontFamily: C.headingFont,
                fontStyle: FontStyle.italic, fontSize: 19)),
              Text(subtitle, style: TextStyle(color: C.blue, fontSize: 11)),
            ])),
          ]),
          const Divider(),
          ...children,
        ]),
      );

  String _evidenceLabel(String value) => switch (value) {
    'scientific' => 'Wissenschaftlich',
    'historical' => 'Historisch',
    'ethnographic' => 'Ethnografisch / historisch',
    'traditional' => 'Traditionell überliefert',
    'community' => 'Community',
    _ => 'Noch nicht eingeordnet',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Wissensanreicherung')),
    body: Container(
      decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [C.pageTop, C.black],
      )),
      child: ListView(padding: const EdgeInsets.all(14), children: [
        _panel('Eintrag im Fokus', 'Recherche wird direkt diesem Archiv-Eintrag zugeordnet.',
          Icons.auto_awesome, [
            Text(widget.entryTitle, style: TextStyle(color: C.cream, fontSize: 17)),
            if (widget.category.trim().isNotEmpty)
              Text(widget.category, style: TextStyle(color: C.blue, fontSize: 12)),
          ]),
        _panel('Rechercheprofil', 'Jeder Bereich nutzt eigene Suchbegriffe, Fachquellen und Sicherheitsprüfungen.',
          Icons.manage_search, [
            DropdownButtonFormField<String>(
              initialValue: profile.id,
              decoration: const InputDecoration(labelText: 'Fachbereich'),
              items: ResearchProfiles.all.map((p) => DropdownMenuItem(
                value: p.id, child: Text(p.label),
              )).toList(),
              onChanged: searching ? null : (id) {
                if (id != null) setState(() => profile = ResearchProfiles.byId(id));
              },
            ),
            const SizedBox(height: 10),
            TextField(controller: term, textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: const InputDecoration(labelText: 'Suchbegriff / Forschungsfrage')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: language,
              decoration: const InputDecoration(labelText: 'Sprache'),
              items: const [
                DropdownMenuItem(value: 'Deutsch', child: Text('Deutsch')),
                DropdownMenuItem(value: 'English', child: Text('English')),
              ],
              onChanged: searching ? null : (value) => setState(() => language = value ?? language),
            ),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: searching ? null : _search,
              icon: searching
                ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.travel_explore),
              label: Text(searching ? 'Recherche läuft …' : 'Wissensquellen suchen'),
            )),
            if (searching) const Padding(
              padding: EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(),
            ),
            if (error.isNotEmpty) Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(error, style: const TextStyle(color: Colors.orangeAccent)),
            ),
          ]),
        if (results.isNotEmpty) _panel('Recherchefunde', '${results.length} Treffer · einzeln prüfbar und speicherbar',
          Icons.library_books, results.map((result) {
            final flags = result['safety_flags'] ?? '';
            final saved = savedUrls.contains(result['url']);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.navy, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: flags.isEmpty
                  ? C.gold.withValues(alpha: .28) : Colors.orange.withValues(alpha: .7)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(result['title'] ?? '', style: TextStyle(
                  color: C.paleGold, fontFamily: C.headingFont, fontSize: 17)),
                const SizedBox(height: 5),
                if ((result['snippet'] ?? '').isNotEmpty)
                  Text(result['snippet']!, style: TextStyle(color: C.cream, fontSize: 12, height: 1.4)),
                const SizedBox(height: 7),
                Wrap(spacing: 5, runSpacing: 5, children: [
                  Chip(label: Text(_evidenceLabel(result['evidence_type'] ?? 'unclassified'))),
                  Chip(label: Text(result['confidence'] == 'moderate'
                    ? 'Vorläufig: moderat' : 'Vorläufig: begrenzt')),
                  if (result['preferred_source'] == 'true')
                    const Chip(label: Text('Bevorzugte Fachquelle')),
                ]),
                if (flags.isNotEmpty) Container(
                  width: double.infinity, margin: const EdgeInsets.only(top: 5),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: Colors.orange.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(9)),
                  child: Text('Sicherheitsprüfung: $flags. Nicht als Anwendungsempfehlung verstehen; Angaben gesondert prüfen.',
                    style: const TextStyle(color: Colors.orangeAccent, fontSize: 11)),
                ),
                Text(result['host'] ?? '', style: TextStyle(color: C.blue, fontSize: 10)),
                Align(alignment: Alignment.centerRight, child: FilledButton.tonalIcon(
                  onPressed: saved ? null : () => _saveResult(result),
                  icon: Icon(saved ? Icons.check : Icons.bookmark_add_outlined),
                  label: Text(saved ? 'Gespeichert' : 'Quelle + Wissen speichern'),
                )),
              ]),
            );
          }).toList()),
        _panel('Gespeicherte Wissensaussagen', 'Jede Aussage bleibt mit Quelle, Herkunftsart und Prüfstatus verbunden.',
          Icons.fact_check_outlined, [
            if (claims.isEmpty) Text('Noch keine Aussagen gespeichert.',
              style: TextStyle(color: C.blue, fontSize: 12)),
            ...claims.map((claim) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(claim['claim_text'] as String,
                maxLines: 3, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: C.cream, fontSize: 13)),
              subtitle: Text('${claim['claim_type']} · ${claim['evidence_type']} · ${claim['review_status']}',
                style: TextStyle(color: C.blue, fontSize: 10)),
              trailing: Icon(Icons.verified_user_outlined, color: C.paleGold, size: 18),
            )),
          ]),
        _panel('Rechercheverlauf', 'Dokumentiert auch fehlgeschlagene oder leere Suchläufe.',
          Icons.history, [
            if (history.isEmpty) Text('Noch keine Recherche durchgeführt.',
              style: TextStyle(color: C.blue, fontSize: 12)),
            ...history.take(8).map((run) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(run['query'] as String, style: TextStyle(color: C.cream, fontSize: 12)),
              subtitle: Text('${run['research_profile']} · ${run['status']}',
                style: TextStyle(color: C.blue, fontSize: 10)),
            )),
          ]),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.navy, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.gold.withValues(alpha: .25))),
          child: Text(
            'Wichtig: Die Suche findet Quellen und Suchausschnitte, sie ersetzt keine fachliche Prüfung. Treffer können unvollständig, veraltet oder falsch zugeordnet sein. Sicherheitsbegriffe lösen Hinweise aus, keine Entwarnung. Speichere nur Aussagen, die du selbst geprüft hast.',
            style: TextStyle(color: C.cream, fontSize: 11, height: 1.45),
          ),
        ),
      ]),
    ),
  );
}

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'repositories.dart';
import 'festival_repository.dart';
import '../core/lunar_phase.dart';

class CompendiumWidgetService {
  CompendiumWidgetService._();
  static final instance = CompendiumWidgetService._();
  static const providers = ['CompendiumSmallWidgetProvider','CompendiumMediumWidgetProvider','CompendiumLargeWidgetProvider'];

  Future<void> refresh() async {
    try {
      final phase = LunarPhaseData.now();
      final entries = await EntryRepository.instance.all();
      final journal = await EntryRepository.instance.all(kind: 'Journal');
      final festivals = await FestivalRepository.instance.festivals();
      final now = DateTime.now();
      final schedule = _festivalSchedule(festivals, now);
      final upcoming = _nextFestival(schedule);
      final latestNote = journal.isEmpty ? null : journal.first;
      // `entries.favorite` is the canonical INTEGER flag in ArchiveSchema.
      // Treat numeric SQLite values defensively and keep only explicitly saved favorites.
      final favorites = entries.where((e) => (e['favorite'] as num?)?.toInt() == 1).take(2).toList();
      final moonCalendar = _nextMoonPhases(now);
      final percent = (phase.illumination * 100).round();
      final data = <String, String>{
        'moon_name': phase.name,
        'moon_percent': '$percent % beleuchtet',
        'moon_age': 'Mondalter ${phase.ageDays.toStringAsFixed(1)} Tage',
        'moon_calendar_1': moonCalendar[0],
        'moon_calendar_2': moonCalendar[1],
        'moon_calendar_3': moonCalendar[2],
        'moon_calendar_4': moonCalendar[3],
        'next_festival': upcoming,
        'festival_schedule': schedule,
        'journal_title': (latestNote?['title'] as String? ?? 'Dein Journal').trim(),
        'journal_preview': _preview(latestNote?['body'] as String? ?? 'Tippe hier, um eine neue Notiz zu schreiben.'),
        'favorite_one': favorites.isEmpty ? 'Noch keine Favoriten' : (favorites[0]['title'] as String? ?? ''),
        'favorite_two': favorites.length < 2 ? '' : (favorites[1]['title'] as String? ?? ''),
        'updated_at': now.toIso8601String(),
      };
      for (final item in data.entries) {
        await HomeWidget.saveWidgetData<String>(item.key, item.value);
      }
      for (final provider in providers) {
        await HomeWidget.updateWidget(androidName: provider);
      }
    } catch (error, stack) {
      debugPrint('Compendium widget refresh failed: $error\n$stack');
    }
  }

  List<String> _nextMoonPhases(DateTime now) {
    // The lunar age is a continuous cycle estimate; quarter phases are
    // projected at 0, 7.3826, 14.7653 and 22.1479 days.
    const cycle = 29.530588853;
    const quarter = cycle / 4;
    const names = ['Neumond', 'Erstes Viertel', 'Vollmond', 'Letztes Viertel'];
    final age = LunarPhaseData.now().ageDays;
    final results = <({DateTime date, String name})>[];
    for (var i = 0; i < 4; i++) {
      var delta = i * quarter - age;
      while (delta <= 0) { delta += cycle; }
      results.add((date: now.add(Duration(minutes: (delta * 1440).round())), name: names[i]));
    }
    results.sort((a, b) => a.date.compareTo(b.date));
    return results.map((item) {
      final date = item.date;
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}. · ${item.name}';
    }).toList();
  }

  String _preview(String raw) {
    final value = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (value.isEmpty) return 'Noch keine Notiz vorhanden.';
    return value.length > 150 ? '${value.substring(0, 147)}…' : value;
  }

  String _festivalSchedule(List<Map<String, Object?>> rows, DateTime now) {
    final candidates = <({DateTime date, String name})>[];
    const months = {'januar':1,'februar':2,'märz':3,'maerz':3,'april':4,'mai':5,'juni':6,'juli':7,'august':8,'september':9,'oktober':10,'november':11,'dezember':12};
    for (final row in rows) {
      final raw = (row['date_value'] as String? ?? '').toLowerCase();
      final match = RegExp(r'(\d{1,2})\.?\s*(?:[-–/]\s*\d{1,2}\.?)?\s*([a-zäöü]+)').firstMatch(raw);
      if (match == null) continue;
      final day = int.tryParse(match.group(1)!);
      final month = months[match.group(2)!];
      if (day == null || month == null || day > 31) continue;
      final name = (row['name'] as String? ?? 'Fest').replaceAll(';',' ').replaceAll('|',' ');
      for (final year in [now.year, now.year + 1]) {
        final date = DateTime(year, month, day);
        if (date.month != month || date.day != day) continue;
        if (year == now.year && date.isBefore(DateTime(now.year, now.month, now.day))) continue;
        candidates.add((date:date,name:name));
      }
    }
    candidates.sort((a,b)=>a.date.compareTo(b.date));
    return candidates.map((item)=>'${item.date.year.toString().padLeft(4,'0')}-${item.date.month.toString().padLeft(2,'0')}-${item.date.day.toString().padLeft(2,'0')}|${item.name}').join(';');
  }

  String _nextFestival(String schedule) {
    if (schedule.isEmpty) return 'Nächstes Fest im Jahreskreis';
    final first = schedule.split(';').first.split('|');
    return first.length == 2 ? 'Nächstes Fest: ${first[1]}' : 'Nächstes Fest im Jahreskreis';
  }
}

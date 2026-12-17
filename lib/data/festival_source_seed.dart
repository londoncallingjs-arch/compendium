import 'package:sqflite/sqflite.dart';

/// Idempotent source-link seed for the 18 built-in festival entries.
/// It never changes festival text or removes user-managed links.
class FestivalSourceSeed {
  static const _items=<Map<String,String>>[
    {'festival':'Samhain','title':'The Celtic Year: Samhain and seasonal festivals','url':'https://www.britannica.com/topic/Samhain','notes':'Encyclopaedia Britannica – Überblick zu Samhain; moderne und historische Einordnung ergänzend kritisch lesen.'},
    {'festival':'Yule / Jul','title':'Yule','url':'https://www.britannica.com/topic/Yule','notes':'Encyclopaedia Britannica – nordisches Julfest und spätere Weihnachtsbräuche.'},
    {'festival':'Imbolc','title':'Brigid and Imbolc in Irish tradition','url':'https://www.britannica.com/topic/Brigid-Irish-deity','notes':'Encyclopaedia Britannica – Brigid; Imbolc-Bezüge regional und quellenkritisch ergänzen.'},
    {'festival':'Ostara','title':'Eostre','url':'https://www.britannica.com/topic/Eostre','notes':'Encyclopaedia Britannica – Eostre und die begrenzte Quellenlage zur historischen Festtradition.'},
    {'festival':'Beltane','title':'Beltane','url':'https://www.britannica.com/topic/Beltane','notes':'Encyclopaedia Britannica – Beltane und keltische Kalendertradition.'},
    {'festival':'Litha','title':'Midsummer','url':'https://www.britannica.com/topic/Midsummer','notes':'Encyclopaedia Britannica – europäische Mittsommerbräuche und regionale Varianten.'},
    {'festival':'Lammas / Lughnasadh','title':'Lughnasadh','url':'https://www.britannica.com/topic/Lughnasadh','notes':'Encyclopaedia Britannica – Lughnasadh als irisches Erntefest.'},
    {'festival':'Mabon','title':'Autumnal equinox','url':'https://www.britannica.com/science/autumnal-equinox','notes':'Encyclopaedia Britannica – astronomischer Hintergrund; Mabon als moderner Festname gesondert einordnen.'},
    {'festival':'Julfest / Jól','title':'Yule and pre-Christian Norse seasonal feasts','url':'https://www.britannica.com/topic/Yule','notes':'Encyclopaedia Britannica – Jul; altnordische Belege und moderne Rekonstruktionen unterscheiden.'},
    {'festival':'Walpurgisnacht / Hexennacht','title':'Walpurgis Night','url':'https://www.britannica.com/topic/Walpurgis-Night','notes':'Encyclopaedia Britannica – Walpurgisnacht, regionale Maibräuche und spätere Hexenvorstellungen.'},
    {'festival':'Rauhnächte','title':'Twelve Days of Christmas and European midwinter customs','url':'https://www.britannica.com/topic/Twelve-Days-of-Christmas','notes':'Encyclopaedia Britannica – Zwölftagezeit; lokale Rauhnachtsbräuche benötigen regionale Quellen.'},
    {'festival':'Sommersonnenwende / Mittsommer','title':'Summer solstice','url':'https://www.britannica.com/science/summer-solstice','notes':'Encyclopaedia Britannica – astronomische Sonnenwende und Mittsommerbräuche.'},
    {'festival':'Frühlingsfeuer / Masleniza','title':'Maslenitsa','url':'https://www.britannica.com/topic/Maslenitsa','notes':'Encyclopaedia Britannica – Maslenitsa, orthodoxer Kalender und regionale Bräuche.'},
    {'festival':'Kupala-Nacht','title':'Kupala Night','url':'https://www.britannica.com/topic/Kupala','notes':'Encyclopaedia Britannica – Kupala-Bräuche; historische und moderne Formen unterscheiden.'},
    {'festival':'Befana','title':'Epiphany','url':'https://www.britannica.com/topic/Epiphany-Christianity','notes':'Encyclopaedia Britannica – Epiphanias; Befana als italienische Volksbrauchsfigur separat einordnen.'},
    {'festival':'Sankt-Johannis-Feuer','title':'St John’s Eve','url':'https://www.britannica.com/topic/Feast-of-Saint-John-the-Baptist','notes':'Encyclopaedia Britannica – Johannistag und europäische Mittsommerfeuer.'},
    {'festival':'Perchten- und Krampuszeit','title':'Krampus','url':'https://www.britannica.com/topic/Krampus','notes':'Encyclopaedia Britannica – Krampus als alpiner Nikolausbrauch; lokale Entwicklung beachten.'},
    {'festival':'Día de Muertos','title':'Day of the Dead','url':'https://www.britannica.com/topic/Day-of-the-Dead','notes':'Encyclopaedia Britannica – Día de Muertos; indigene und katholische Einflüsse und regionale Vielfalt.'},
  ];

  static Future<int> seed(Database db) async {
    final now=DateTime.now().toIso8601String();
    var linked=0;
    await db.transaction((txn) async {
      for(final item in _items) {
        final festivals=await txn.query('festivals',columns:['id'],where:'name=? AND is_custom=0',whereArgs:[item['festival']],limit:1);
        if(festivals.isEmpty) continue;
        final festivalId=festivals.first['id'] as int;
        final found=await txn.query('sources',columns:['id'],where:'url=?',whereArgs:[item['url']],limit:1);
        final sourceId=found.isNotEmpty
          ? found.first['id'] as int
          : await txn.insert('sources',{
              'title':item['title'],
              'source_type':'Historische Fachquelle',
              'author':'Encyclopaedia Britannica',
              'year':'',
              'url':item['url'],
              'tradition':'Festearchiv',
              'locator':item['festival'],
              'notes':item['notes'],
              'original_text':'',
              'created':now,
              'updated':now,
            });
        final existingLink=await txn.query('festival_source_links',columns:['id'],where:'festival_id=? AND source_id=?',whereArgs:[festivalId,sourceId],limit:1);
        if(existingLink.isEmpty) {
          await txn.insert('festival_source_links',{'festival_id':festivalId,'source_id':sourceId});
          linked++;
        }
      }
    });
    return linked;
  }
}

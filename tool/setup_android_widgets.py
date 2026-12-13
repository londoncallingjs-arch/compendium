from pathlib import Path
import re
import urllib.request

ROOT = Path("android/app/src/main")
MANIFEST = ROOT / "AndroidManifest.xml"
KOTLIN_ROOT = ROOT / "kotlin"
RES = ROOT / "res"

def write(path: Path, content: str):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.strip() + "\n", encoding="utf-8")

main_activity = next(KOTLIN_ROOT.rglob("MainActivity.kt"), None)
if main_activity is None:
    raise SystemExit("MainActivity.kt not found after Flutter Android scaffold generation.")
match = re.search(r"^package\s+([A-Za-z0-9_.]+)", main_activity.read_text(encoding="utf-8"), re.M)
if not match:
    raise SystemExit("Could not determine Android application package from MainActivity.kt.")
package = match.group(1)
package_dir = main_activity.parent

kotlin = f"""
package {package}

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

abstract class CompendiumBaseWidgetProvider : HomeWidgetProvider() {{
    abstract fun layoutResource(): Int
    private fun currentMoon(): Array<String> {{
        val jd = System.currentTimeMillis() / 86400000.0 + 2440587.5
        val d = jd - 2451545.0
        fun rad(v: Double) = v * Math.PI / 180.0
        fun norm(v: Double) = ((v % 360.0) + 360.0) % 360.0
        val D = norm(297.8501921 + 12.190749117 * d)
        val M = norm(357.5291092 + 0.98560028 * d)
        val mp = norm(134.9633964 + 13.06499295 * d)
        val correction = 6.289 * kotlin.math.sin(rad(mp)) - 2.100 * kotlin.math.sin(rad(M)) + 1.274 * kotlin.math.sin(rad(2 * D - mp)) + 0.658 * kotlin.math.sin(rad(2 * D)) + 0.214 * kotlin.math.sin(rad(2 * mp)) + 0.110 * kotlin.math.sin(rad(D))
        val elongation = norm(D + correction)
        val illumination = ((1 - kotlin.math.cos(rad(elongation))) / 2 * 100).toInt()
        val age = elongation / 360.0 * 29.530588853
        val names = listOf("Neumond", "Zunehmende Sichel", "Erstes Viertel", "Zunehmender Mond", "Vollmond", "Abnehmender Mond", "Letztes Viertel", "Abnehmende Sichel")
        val phaseIndex = (kotlin.math.round(elongation / 45.0).toInt()) % 8
        return arrayOf(names[phaseIndex], String.format("%d %% beleuchtet", illumination), String.format("Mondalter %.1f Tage", age))
    }}
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {{
        appWidgetIds.forEach {{ widgetId ->
            val views = RemoteViews(context.packageName, layoutResource()).apply {{
                val moon = currentMoon()
                setTextViewText(R.id.widget_moon_name, moon[0])
                setTextViewText(R.id.widget_moon_percent, moon[1])
                setTextViewText(R.id.widget_moon_age, moon[2])
                setTextViewText(R.id.widget_moon_calendar_1, widgetData.getString("moon_calendar_1", "Neumond"))
                setTextViewText(R.id.widget_moon_calendar_2, widgetData.getString("moon_calendar_2", "Erstes Viertel"))
                setTextViewText(R.id.widget_moon_calendar_3, widgetData.getString("moon_calendar_3", "Vollmond"))
                setTextViewText(R.id.widget_moon_calendar_4, widgetData.getString("moon_calendar_4", "Letztes Viertel"))
                val today = SimpleDateFormat("yyyy-MM-dd", Locale.GERMANY).format(Date())
                val nextFestival = (widgetData.getString("festival_schedule", "") ?: "").split(";").mapNotNull {{ item ->
                    val parts = item.split("|", limit = 2)
                    if (parts.size == 2 && parts[0] >= today) parts[0] to parts[1] else null
                }}.minByOrNull {{ it.first }}
                setTextViewText(R.id.widget_next_festival, nextFestival?.second ?: widgetData.getString("next_festival", "Jahreskreis"))
                setTextViewText(R.id.widget_journal_title, widgetData.getString("journal_title", "Dein Journal"))
                setTextViewText(R.id.widget_journal_preview, widgetData.getString("journal_preview", "Tippe hier für eine neue Notiz."))
                setTextViewText(R.id.widget_favorite_one, widgetData.getString("favorite_one", "Noch keine Favoriten"))
                setTextViewText(R.id.widget_favorite_two, widgetData.getString("favorite_two", ""))
                val appIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.widget_root, appIntent)
                val journalIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("compendium://journal"))
                setOnClickPendingIntent(R.id.widget_note, journalIntent)
                val quickRoutes = mapOf(
                    R.id.widget_quick_ritual to "rituals",
                    R.id.widget_quick_material to "materials",
                    R.id.widget_quick_journal to "journal",
                    R.id.widget_quick_recipes to "recipes",
                    R.id.widget_quick_workshop to "workshop",
                    R.id.widget_quick_inventory to "inventory",
                    R.id.widget_quick_moon to "moon",
                    R.id.widget_quick_collection to "collection",
                    R.id.widget_quick_physical to "physical"
                )
                quickRoutes.forEach {{ (viewId, route) ->
                    val intent = HomeWidgetLaunchIntent.getActivity(
                        context, MainActivity::class.java, Uri.parse("compendium://$route")
                    )
                    setOnClickPendingIntent(viewId, intent)
                }}
            }}
            appWidgetManager.updateAppWidget(widgetId, views)
        }}
    }}
}}

class CompendiumSmallWidgetProvider : CompendiumBaseWidgetProvider() {{
    override fun layoutResource() = R.layout.compendium_widget_small
}}
class CompendiumMediumWidgetProvider : CompendiumBaseWidgetProvider() {{
    override fun layoutResource() = R.layout.compendium_widget_medium
}}
class CompendiumLargeWidgetProvider : CompendiumBaseWidgetProvider() {{
    override fun layoutResource() = R.layout.compendium_widget_large
}}
"""
write(package_dir / "CompendiumWidgetProvider.kt", kotlin)

background = """<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient android:angle="135" android:startColor="#172943" android:endColor="#070A10"/>
    <corners android:radius="18dp"/>
    <stroke android:width="1dp" android:color="#C9A86A"/>
</shape>
"""
write(RES / "drawable" / "compendium_widget_background.xml", background)

botanical_divider = """<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="96dp" android:height="18dp"
    android:viewportWidth="96" android:viewportHeight="18">
    <path android:fillColor="#00000000" android:strokeColor="#C9A86A" android:strokeWidth="1.1"
        android:pathData="M3,14 C25,1 68,1 93,14"/>
    <path android:fillColor="#00000000" android:strokeColor="#C9A86A" android:strokeWidth="1"
        android:pathData="M24,8 C15,0 10,2 12,8 C16,12 21,11 24,8 M37,5 C31,0 27,2 29,7 C32,10 35,9 37,5 M72,8 C81,0 86,2 84,8 C80,12 75,11 72,8 M59,5 C65,0 69,2 67,7 C64,10 61,9 59,5"/>
</vector>
"""
write(RES / "drawable" / "compendium_botanical_divider.xml", botanical_divider)

def widget_layout(kind: str) -> str:
    small = kind == "small"
    medium = kind == "medium"
    large = kind == "large"
    title = "Mond & Schnellzugriff" if small else ("Mein Grimoire" if medium else "Das magische Archiv")
    body = """
        <TextView android:id="@+id/widget_moon_name" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Zunehmender Mond" android:textColor="#E7D09B" android:textSize="19sp" android:textStyle="italic" android:fontFamily="serif"/>
        <TextView android:id="@+id/widget_moon_percent" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="72 % beleuchtet" android:textColor="#F1E8D8" android:textSize="13sp" android:fontFamily="serif"/>
        <TextView android:id="@+id/widget_moon_age" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Mondalter" android:textColor="#9AABC0" android:textSize="10sp" android:fontFamily="serif"/>
        <LinearLayout android:id="@+id/widget_quick_access" android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:gravity="center" android:layout_marginTop="6dp">
            <TextView android:id="@+id/widget_quick_ritual" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="✧ Rituale" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_quick_material" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="❧ Material" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_quick_journal" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="♡ Journal" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
        </LinearLayout>
    """
    if large:
        body += """
        <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:gravity="center">
            <TextView android:id="@+id/widget_quick_recipes" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="✿ Rezepte" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_quick_workshop" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="⚒ Werkstatt" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_quick_inventory" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="▣ Inventar" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
        </LinearLayout>
        <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:gravity="center">
            <TextView android:id="@+id/widget_quick_moon" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="☾ Mond" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_quick_collection" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="❖ Sammlung" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_quick_physical" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:text="▤ Physisch" android:textColor="#E7D09B" android:textSize="10sp" android:gravity="center" android:fontFamily="serif"/>
        </LinearLayout>
        """
    else:
        body += """
        <TextView android:id="@+id/widget_quick_recipes" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_quick_workshop" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_quick_inventory" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_quick_moon" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_quick_collection" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_quick_physical" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        """
    if not small:
        body += """
        <TextView android:id="@+id/widget_next_festival" android:layout_width="match_parent" android:layout_height="wrap_content" android:layout_marginTop="7dp" android:text="Nächstes Fest im Jahreskreis" android:textColor="#E7D09B" android:textSize="13sp" android:fontFamily="serif"/>
        """
    else:
        body += """
        <TextView android:id="@+id/widget_next_festival" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        """
    if large:
        body += """
        <View android:layout_width="match_parent" android:layout_height="1dp" android:layout_marginTop="7dp" android:background="#806E4A"/>
        <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Nächste Mondphasen" android:textColor="#E7D09B" android:textSize="13sp" android:layout_marginTop="5dp" android:fontFamily="serif"/>
        <TextView android:id="@+id/widget_moon_calendar_1" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#F1E8D8" android:textSize="11sp"/>
        <TextView android:id="@+id/widget_moon_calendar_2" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#F1E8D8" android:textSize="11sp"/>
        <TextView android:id="@+id/widget_moon_calendar_3" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#F1E8D8" android:textSize="11sp"/>
        <TextView android:id="@+id/widget_moon_calendar_4" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#F1E8D8" android:textSize="11sp"/>
        """
    else:
        body += """
        <TextView android:id="@+id/widget_moon_calendar_1" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_moon_calendar_2" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_moon_calendar_3" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_moon_calendar_4" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        """
    if large:
        body += """
        <View android:layout_width="match_parent" android:layout_height="1dp" android:layout_marginTop="8dp" android:layout_marginBottom="6dp" android:background="#806E4A"/>
        <LinearLayout android:id="@+id/widget_note" android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="vertical" android:padding="7dp" android:background="#201B2430">
            <TextView android:id="@+id/widget_journal_title" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Dein Journal" android:textColor="#E7D09B" android:textSize="16sp" android:textStyle="italic" android:fontFamily="serif"/>
            <TextView android:id="@+id/widget_journal_preview" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Tippe hier, um eine Notiz zu schreiben." android:textColor="#F1E8D8" android:textSize="12sp" android:maxLines="2" android:ellipsize="end" android:fontFamily="serif"/>
        </LinearLayout>
        <TextView android:layout_width="match_parent" android:layout_height="wrap_content" android:layout_marginTop="5dp" android:text="♡ Favoriten" android:textColor="#E7D09B" android:textSize="13sp" android:fontFamily="serif"/>
        <TextView android:id="@+id/widget_favorite_one" android:layout_width="match_parent" android:layout_height="wrap_content" android:text="Noch keine Favoriten" android:textColor="#F1E8D8" android:textSize="12sp" android:maxLines="1" android:ellipsize="end"/>
        <TextView android:id="@+id/widget_favorite_two" android:layout_width="match_parent" android:layout_height="wrap_content" android:textColor="#F1E8D8" android:textSize="12sp" android:maxLines="1" android:ellipsize="end"/>
        """
    else:
        body += """
        <TextView android:id="@+id/widget_journal_title" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_journal_preview" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_favorite_one" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <TextView android:id="@+id/widget_favorite_two" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        <FrameLayout android:id="@+id/widget_note" android:layout_width="1dp" android:layout_height="1dp" android:visibility="gone"/>
        """
    title = title.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;").replace(">", "&gt;")
    return f"""<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/widget_root" android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="vertical" android:padding="12dp" android:background="@drawable/compendium_widget_background">
    <TextView android:layout_width="match_parent" android:layout_height="wrap_content"
        android:text="{title}" android:textColor="#E7D09B" android:textSize="16sp"
        android:fontFamily="serif" android:textStyle="italic" android:gravity="center"/>
    <ImageView android:layout_width="82dp" android:layout_height="16dp" android:layout_gravity="center" android:src="@drawable/compendium_botanical_divider" android:contentDescription="@null"/>
    <TextView android:layout_width="match_parent" android:layout_height="wrap_content"
        android:text="☾   ✦   ❧   ✦   ☽" android:textColor="#C9A86A" android:textSize="12sp" android:gravity="center"/>
    {body}
</LinearLayout>
"""

for kind in ("small", "medium", "large"):
    write(RES / "layout" / f"compendium_widget_{kind}.xml", widget_layout(kind))
    write(RES / "xml" / f"compendium_widget_{kind}_info.xml", f"""<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="{110 if kind == 'small' else 180 if kind == 'medium' else 250}dp"
    android:minHeight="{130 if kind == 'small' else 160 if kind == 'medium' else 260}dp"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/compendium_widget_{kind}"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen"/>
""")

manifest = MANIFEST.read_text(encoding="utf-8")
receiver_block = ""
for kind, cls, label in (("small","CompendiumSmallWidgetProvider","Compendium · Klein"),("medium","CompendiumMediumWidgetProvider","Compendium · Mittel"),("large","CompendiumLargeWidgetProvider","Compendium · Groß")):
    receiver_block += f"""
        <receiver android:name="{package}.{cls}" android:label="{label}" android:exported="true">
            <intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE" /></intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/compendium_widget_{kind}_info" />
        </receiver>
"""
if "CompendiumSmallWidgetProvider" not in manifest:
    manifest = manifest.replace("</application>", receiver_block + "\n    </application>", 1)
if "compendium://journal" not in manifest:
    activity_close = manifest.find("</activity>")
    if activity_close < 0:
        raise SystemExit("MainActivity closing tag not found in AndroidManifest.xml.")
    deep_link = """
            <intent-filter>
                <action android:name="es.antonborri.home_widget.action.LAUNCH" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="compendium" />
            </intent-filter>
"""
    manifest = manifest[:activity_close] + deep_link + manifest[activity_close:]
MANIFEST.write_text(manifest, encoding="utf-8")

# Package the same serif family names in Android resources for widget typography.
font_dir = RES / "font"
font_dir.mkdir(parents=True, exist_ok=True)
fonts = {
    "compendium_cormorant_italic.ttf": "https://raw.githubusercontent.com/google/fonts/main/ofl/cormorantgaramond/CormorantGaramond-Italic%5Bwght%5D.ttf",
    "compendium_eb_garamond.ttf": "https://raw.githubusercontent.com/google/fonts/main/ofl/ebgaramond/EBGaramond%5Bwght%5D.ttf",
}
for filename, url in fonts.items():
    target = font_dir / filename
    if not target.is_file() or target.stat().st_size == 0:
        try:
            request = urllib.request.Request(url, headers={"User-Agent":"Mozilla/5.0"})
            with urllib.request.urlopen(request, timeout=25) as response:
                payload = response.read()
            if not payload:
                raise ValueError("empty font response")
            target.write_bytes(payload)
        except Exception as error:
            # A failed/partial font download must never stop Android scaffold generation.
            try:
                target.unlink(missing_ok=True)
            except OSError:
                pass
            print(f"Font download unavailable for {filename}; Android serif fallback will be used: {error}")
available_fonts = {name: (font_dir / name).is_file() and (font_dir / name).stat().st_size > 0 for name in fonts}
if not all(available_fonts.values()):
    print("One or more Grimoire fonts are unavailable; continuing with the built-in Android serif font.")
license_dir = ROOT / "assets" / "fonts"
license_dir.mkdir(parents=True, exist_ok=True)
for family in ("cormorantgaramond", "ebgaramond"):
    license_url = "https://raw.githubusercontent.com/google/fonts/main/ofl/" + family + "/OFL.txt"
    license_path = license_dir / (family + "_OFL.txt")
    if not license_path.exists():
        try:
            request = urllib.request.Request(license_url, headers={"User-Agent":"Mozilla/5.0"})
            with urllib.request.urlopen(request, timeout=25) as response:
                license_path.write_bytes(response.read())
        except Exception as error:
            print(f"Font license download unavailable for {family}; continuing: {error}")
print("Configured three Compendium Android home-screen widget sizes with the Grimoire fonts.")

# Use the exact Grimoire serif families in the native widget when the font files
# are reachable during the Codemagic scaffold step; keep Android serif fallback otherwise.
cormorant_font = font_dir / "compendium_cormorant_italic.ttf"
eb_font = font_dir / "compendium_eb_garamond.ttf"
for layout_file in (RES / "layout").glob("compendium_widget_*.xml"):
    xml = layout_file.read_text(encoding="utf-8")
    if eb_font.is_file() and eb_font.stat().st_size > 0:
        xml = xml.replace('android:fontFamily="serif"', 'android:fontFamily="@font/compendium_eb_garamond"')
    if cormorant_font.is_file() and cormorant_font.stat().st_size > 0:
        xml = xml.replace('android:fontFamily="@font/compendium_eb_garamond" android:textStyle="italic"',
                          'android:fontFamily="@font/compendium_cormorant_italic" android:textStyle="italic"')
    layout_file.write_text(xml, encoding="utf-8")

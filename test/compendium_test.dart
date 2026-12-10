import 'package:flutter_test/flutter_test.dart';
import 'package:compendium/main.dart';

void main() {
  group('COMPENDIUM catalog', () {
    test('contains the expected entry types', () {
      expect(kinds, containsAll(['Ritual', 'Material', 'Wissen', 'Import', 'Journal']));
      expect(kinds.toSet().length, kinds.length, reason: 'Entry types should not be duplicated.');
    });

    test('material catalog includes common groups', () {
      expect(materialGroups, containsAll([
        'Pflanzen & Kräuter',
        'Kerzen, Wachs & Dochte',
        'Steine, Kristalle & Mineralien',
        'Wasser, Eis & Schnee',
      ]));
      expect(materialGroups.toSet().length, materialGroups.length,
          reason: 'Material groups should not be duplicated.');
    });

    test('entry states include ownership and grimoire transfer options', () {
      expect(inventoryStates, containsAll(['Unbekannt', 'Besitze ich', 'Möchte ich haben']));
      expect(entryStatuses, contains('Ins Grimoire übertragen'));
    });
  });

  group('lunar phase calculation', () {
    test('returns normalized values for a known date', () {
      final phase = LunarPhaseData.calculate(DateTime.utc(2026, 12, 11));

      expect(phase.elongation, inInclusiveRange(0, 360));
      expect(phase.illumination, inInclusiveRange(0, 1));
      expect(phase.ageDays, inInclusiveRange(0, 29.6));
      expect(phase.name, isNotEmpty);
    });
  });

  testWidgets('main app opens and shows its identity and navigation', (tester) async {
    await tester.pumpWidget(const CompendiumApp());
    await tester.pump();

    expect(find.text('Mein Grimoire'), findsOneWidget);
    expect(find.text('ARCANA · NATURA · FOLKLORE'), findsOneWidget);
    expect(find.text('DEIN PERSÖNLICHES ARCHIV'), findsOneWidget);
    expect(find.text('Suche in deinem Grimoire ...'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Sammlung'), findsOneWidget);
    expect(find.text('Import'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Mehr'), findsOneWidget);
  });
}

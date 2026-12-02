import 'package:flutter_test/flutter_test.dart';
import 'package:compendium/main.dart';

void main() {
  test('archive catalog contains the expected entry types', () {
    expect(kinds, containsAll(['Ritual', 'Material', 'Wissen', 'Import', 'Journal']));
  });

  test('material catalog is available and includes common groups', () {
    expect(materialGroups, containsAll([
      'Pflanzen & Kräuter',
      'Kerzen, Wachs & Dochte',
      'Steine, Kristalle & Mineralien',
      'Wasser, Eis & Schnee',
    ]));
  });

  test('entry states include ownership and grimoire transfer options', () {
    expect(inventoryStates, contains('Besitze ich'));
    expect(entryStatuses, contains('Ins Grimoire übertragen'));
  });
}

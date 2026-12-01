import 'package:flutter_test/flutter_test.dart';
import 'package:sql_veyat/data/tool_catalog.dart';

void main() {
  test('araç kataloğu dolu ve komut üretiyor', () {
    expect(toolCatalog.isNotEmpty, true);
    final all = toolCatalog.expand((c) => c.tools).toList();
    expect(all.length, greaterThan(20));
    for (final t in all) {
      expect(t.build('example.com').isNotEmpty, true);
    }
  });

  test('hedefsiz araçlar hedefsiz komut üretir', () {
    final none = toolCatalog
        .expand((c) => c.tools)
        .where((t) => t.input == ToolInput.none);
    for (final t in none) {
      expect(t.build('').contains('""'), false);
    }
  });
}

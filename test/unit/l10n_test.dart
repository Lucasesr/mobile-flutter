import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tradução ausente quebra o teste (e por isso o build): pt é o modelo, en e es precisam das mesmas chaves.
void main() {
  Set<String> keysOf(String locale) {
    final map = jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync()) as Map<String, Object?>;
    return map.keys.where((k) => !k.startsWith('@')).toSet();
  }

  test('pt, en e es têm as mesmas chaves', () {
    final pt = keysOf('pt');
    for (final locale in ['en', 'es']) {
      final other = keysOf(locale);
      expect(pt.difference(other), isEmpty, reason: 'faltam em $locale');
      expect(other.difference(pt), isEmpty, reason: 'sobrando em $locale');
    }
  });

  test('nenhum valor vazio', () {
    for (final locale in ['pt', 'en', 'es']) {
      final map = jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync()) as Map<String, Object?>;
      for (final e in map.entries.where((e) => !e.key.startsWith('@'))) {
        expect((e.value as String).trim(), isNotEmpty, reason: '${e.key} em $locale');
      }
    }
  });
}

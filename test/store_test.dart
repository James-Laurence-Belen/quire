import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quire/data/store.dart';
import 'package:quire/data/vault.dart';

void main() {
  setUpAll(() => Vault.iterations = 1000);

  final item = StoredItem(
    id: 'n1',
    kind: 'notebook',
    updatedAt: DateTime.fromMillisecondsSinceEpoch(1760000000000),
    data: const {'title': 'Recipes', 'cloth': 'tobacco'},
  );

  test('a stored document is only a version and one sealed blob', () async {
    final (vault, _) = await Vault.create('pass-phrase');
    final doc = await sealDocument(vault, item);
    expect(doc.keys, unorderedEquals(['v', 'blob']));
    expect(doc['v'], documentVersion);
    final text = jsonEncode(doc);
    for (final clear in ['notebook', 'Recipes', 'tobacco', '1760000000000']) {
      expect(text, isNot(contains(clear)));
    }
  });

  test('sealed documents open back to the same item', () async {
    final (vault, _) = await Vault.create('pass-phrase');
    final back = (await openDocument(
      vault,
      'n1',
      await sealDocument(vault, item),
    ))!;
    expect(back.id, 'n1');
    expect(back.kind, 'notebook');
    expect(back.updatedAt, item.updatedAt);
    expect(back.data, item.data);
  });

  test('old documents (kind and time beside the blob) still open', () async {
    final (vault, _) = await Vault.create('pass-phrase');
    final old = {
      'v': 1,
      'kind': 'notebook',
      'updatedAt': 1760000000000,
      'blob': await vault.seal(item.data),
    };
    final back = (await openDocument(vault, 'n1', old))!;
    expect(back.kind, 'notebook');
    expect(back.updatedAt, item.updatedAt);
    expect(back.data, item.data);
  });

  test('a document sealed with another key is skipped', () async {
    final (mine, _) = await Vault.create('one');
    final (theirs, _) = await Vault.create('two');
    final doc = await sealDocument(theirs, item);
    expect(await openDocument(mine, 'n1', doc), isNull);
  });
}

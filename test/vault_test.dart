import 'package:flutter_test/flutter_test.dart';
import 'package:quire/data/vault.dart';

void main() {
  test('a sealed page opens only with the right key', () async {
    final (vault, record) = await Vault.create('correct horse battery');
    final sealed = await vault.seal({'title': 'Dream', 'n': 3});
    expect(sealed.contains('Dream'), isFalse);
    expect(await vault.open(sealed), {'title': 'Dream', 'n': 3});

    // A new phone: the passphrase unwraps the same key.
    final again = await Vault.unlock(
      KeyRecord.fromJson(record.toJson()),
      'correct horse battery',
    );
    expect(await again.open(sealed), {'title': 'Dream', 'n': 3});

    // A cached key restores it too.
    final cached = Vault.fromKeyBytes(await vault.exportKey());
    expect(await cached.open(sealed), {'title': 'Dream', 'n': 3});
  });

  test('a wrong passphrase is refused', () async {
    final (_, record) = await Vault.create('correct horse battery');
    expect(
      () => Vault.unlock(record, 'wrong'),
      throwsA(isA<WrongPassphrase>()),
    );
  });
}

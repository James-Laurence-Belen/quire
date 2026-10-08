import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Thrown when a passphrase doesn't unlock the notebook.
class WrongPassphrase implements Exception {
  const WrongPassphrase();
}

/// The record stored online that lets a passphrase unlock the notebook on
/// any phone: the random data key, wrapped by a key derived from the
/// passphrase. The passphrase itself is never stored or sent anywhere.
class KeyRecord {
  const KeyRecord({
    required this.salt,
    required this.iterations,
    required this.wrapped,
  });

  factory KeyRecord.fromJson(Map<String, dynamic> json) => KeyRecord(
    salt: base64Decode(json['salt'] as String),
    iterations: json['iterations'] as int,
    wrapped: base64Decode(json['wrapped'] as String),
  );

  final List<int> salt;
  final int iterations;

  /// nonce | ciphertext | mac of the 32-byte data key.
  final List<int> wrapped;

  Map<String, dynamic> toJson() => {
    'v': 1,
    'kdf': 'pbkdf2-hmac-sha256',
    'cipher': 'aes-256-gcm',
    'salt': base64Encode(salt),
    'iterations': iterations,
    'wrapped': base64Encode(wrapped),
  };
}

/// Encrypts everything that leaves the phone. Every note, title, tag and
/// notebook is sealed with one random 256-bit data key (AES-256-GCM) before
/// it is uploaded, so neither Google nor the Firebase project owner can
/// read it. The data key is wrapped by the person's passphrase.
class Vault {
  Vault._(this._key);

  /// PBKDF2 rounds for new records. Tests lower it; records keep their own
  /// count, so changing it never breaks an old one.
  static int iterations = 310000;
  static final _cipher = AesGcm.with256bits();

  final SecretKey _key;

  /// The raw data key, for caching in the phone's secure storage.
  Future<List<int>> exportKey() => _key.extractBytes();

  static Vault fromKeyBytes(List<int> bytes) => Vault._(SecretKey(bytes));

  /// First use: makes a new data key and wraps it with [passphrase].
  static Future<(Vault, KeyRecord)> create(String passphrase) async {
    final vault = Vault._(await _cipher.newSecretKey());
    return (vault, await vault.wrapWith(passphrase));
  }

  /// Wraps this key with [passphrase]: the record that later unlocks it.
  /// Changing a password rewraps the same key, so nothing else changes.
  Future<KeyRecord> wrapWith(String passphrase) async {
    final salt = SecretKeyData.random(length: 16).bytes;
    final kek = await _derive(passphrase, salt, iterations);
    final box = await _cipher.encrypt(
      await _key.extractBytes(),
      secretKey: kek,
    );
    return KeyRecord(
      salt: salt,
      iterations: iterations,
      wrapped: box.concatenation(),
    );
  }

  /// A new phone: unwraps the data key. A wrong passphrase fails the
  /// authentication check and throws [WrongPassphrase].
  static Future<Vault> unlock(KeyRecord record, String passphrase) async {
    final kek = await _derive(passphrase, record.salt, record.iterations);
    try {
      final bytes = await _cipher.decrypt(
        SecretBox.fromConcatenation(
          record.wrapped,
          nonceLength: _cipher.nonceLength,
          macLength: _cipher.macAlgorithm.macLength,
        ),
        secretKey: kek,
      );
      return Vault._(SecretKey(bytes));
    } on SecretBoxAuthenticationError {
      throw const WrongPassphrase();
    }
  }

  /// Seals a JSON object into one opaque string.
  Future<String> seal(Map<String, dynamic> json) async {
    final box = await _cipher.encrypt(
      utf8.encode(jsonEncode(json)),
      secretKey: _key,
    );
    return base64Encode(box.concatenation());
  }

  /// Opens a string made by [seal].
  Future<Map<String, dynamic>> open(String sealed) async {
    final bytes = await _cipher.decrypt(
      SecretBox.fromConcatenation(
        base64Decode(sealed),
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      ),
      secretKey: _key,
    );
    return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  }

  /// Slow on purpose (it guards the passphrase against guessing), so it
  /// runs off the UI thread.
  static Future<SecretKey> _derive(
    String passphrase,
    List<int> salt,
    int iterations,
  ) async {
    final bytes = await Isolate.run(() async {
      final kdf = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: 256,
      );
      final key = await kdf.deriveKeyFromPassword(
        password: passphrase,
        nonce: salt,
      );
      return Uint8List.fromList(await key.extractBytes());
    });
    return SecretKey(bytes);
  }
}

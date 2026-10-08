import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'library.dart';
import 'store.dart';
import 'vault.dart';

/// Who is signed in (Google), or null.
final authUserProvider = StreamProvider<User?>(
  (ref) => FirebaseAuth.instance.authStateChanges(),
);

enum VaultStatus {
  /// No one is signed in.
  signedOut,

  /// Looking for this person's key (on the phone, then online).
  checking,

  /// First use: they need to choose a passphrase.
  needsSetup,

  /// A new phone: they need to enter their passphrase.
  needsUnlock,

  /// The notebook is open.
  unlocked,

  /// The key record couldn't be fetched (first use offline).
  offline,
}

class VaultState {
  const VaultState(this.status, {this.uid, this.vault, this.record});

  final VaultStatus status;
  final String? uid;
  final Vault? vault;
  final KeyRecord? record;
}

/// Opens the person's encrypted notebook. The data key is cached in the
/// phone's secure storage (Android Keystore), so the passphrase is asked
/// only on a new phone or after signing out.
class VaultController extends Notifier<VaultState> {
  static const _storage = FlutterSecureStorage();

  static String _cacheKey(String uid) => 'quire.datakey.$uid';

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  @override
  VaultState build() {
    final user = ref.watch(authUserProvider).value;
    if (user == null) return const VaultState(VaultStatus.signedOut);
    unawaited(_load(user.uid));
    return VaultState(VaultStatus.checking, uid: user.uid);
  }

  Future<void> _load(String uid) async {
    String? cached;
    try {
      cached = await _storage.read(key: _cacheKey(uid));
    } on Exception {
      // An unreadable cache (say, keystore reset) just means asking for
      // the passphrase again.
      await _storage.delete(key: _cacheKey(uid));
    }
    if (cached != null) {
      _set(
        VaultState(
          VaultStatus.unlocked,
          uid: uid,
          vault: Vault.fromKeyBytes(base64Decode(cached)),
        ),
      );
      return;
    }
    try {
      final snap = await _userDoc(uid).get();
      final key = snap.data()?['key'];
      _set(
        key is Map
            ? VaultState(
                VaultStatus.needsUnlock,
                uid: uid,
                record: KeyRecord.fromJson(Map<String, dynamic>.from(key)),
              )
            : VaultState(VaultStatus.needsSetup, uid: uid),
      );
    } on FirebaseException {
      _set(VaultState(VaultStatus.offline, uid: uid));
    }
  }

  void _set(VaultState next) {
    // Ignore a late result for someone who has since signed out.
    if (state.uid == next.uid) state = next;
  }

  /// Retry after being offline.
  Future<void> retry() async {
    final uid = state.uid;
    if (uid == null) return;
    state = VaultState(VaultStatus.checking, uid: uid);
    await _load(uid);
  }

  /// First use: choose the passphrase, save the wrapped key online, and
  /// put the welcome page on the desk.
  Future<void> setUp(String passphrase) async {
    final uid = state.uid;
    if (uid == null) return;
    final (vault, record) = await Vault.create(passphrase);
    await _userDoc(uid).set({'key': record.toJson()});
    await _cache(uid, vault);
    final store = FirestoreNoteStore(uid: uid, vault: vault);
    final welcome = welcomePage(store.newId(), DateTime.now());
    await store.put(
      StoredItem(
        id: welcome.id,
        kind: 'page',
        updatedAt: welcome.edited,
        data: welcome.toJson(),
      ),
    );
    state = VaultState(VaultStatus.unlocked, uid: uid, vault: vault);
  }

  /// A new phone: throws [WrongPassphrase] if it doesn't open.
  Future<void> unlock(String passphrase) async {
    final uid = state.uid;
    final record = state.record;
    if (uid == null || record == null) return;
    final vault = await Vault.unlock(record, passphrase);
    await _cache(uid, vault);
    state = VaultState(VaultStatus.unlocked, uid: uid, vault: vault);
  }

  Future<void> _cache(String uid, Vault vault) async => _storage.write(
    key: _cacheKey(uid),
    value: base64Encode(await vault.exportKey()),
  );

  /// Signs out and forgets the key on this phone (the notes stay online,
  /// encrypted, for the next sign-in).
  Future<void> signOut() async {
    final uid = state.uid;
    if (uid != null) await _storage.delete(key: _cacheKey(uid));
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn.instance.signOut();
  }
}

final vaultProvider = NotifierProvider<VaultController, VaultState>(
  VaultController.new,
);

/// The open notebook's store, or null while signed out or locked.
final noteStoreProvider = Provider<NoteStore?>((ref) {
  final v = ref.watch(vaultProvider);
  if (v.status != VaultStatus.unlocked || v.uid == null || v.vault == null) {
    return null;
  }
  return FirestoreNoteStore(uid: v.uid!, vault: v.vault!);
});

/// The project's web OAuth client; Google issues ID tokens for it.
const _webClientId =
    '664805064237-qn61r5bqt9467g6a2k0fgj8qcb324qp5.apps.googleusercontent.com';

var _googleReady = false;

/// Google sign-in with the phone's own account picker, handed to Firebase.
/// Returns quietly if the person backs out of the picker.
Future<void> signInWithGoogle() async {
  final google = GoogleSignIn.instance;
  if (!_googleReady) {
    await google.initialize(serverClientId: _webClientId);
    _googleReady = true;
  }
  final GoogleSignInAccount account;
  try {
    account = await google.authenticate();
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled) return;
    rethrow;
  }
  final idToken = account.authentication.idToken;
  await FirebaseAuth.instance.signInWithCredential(
    GoogleAuthProvider.credential(idToken: idToken),
  );
}

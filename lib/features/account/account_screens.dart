import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/session.dart';
import '../../data/vault.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/room.dart';
import '../shelf/shelf_screen.dart';

/// Decides what the person sees: sign in, set or enter their passphrase,
/// or their shelf.
class AppGate extends ConsumerWidget {
  const AppGate({
    super.key,
    required this.lamplight,
    required this.onToggleLamp,
  });

  final bool lamplight;
  final VoidCallback onToggleLamp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vault = ref.watch(vaultProvider);
    return switch (vault.status) {
      VaultStatus.signedOut => const _SignIn(),
      VaultStatus.checking => const _Cover(child: SizedBox.shrink()),
      VaultStatus.needsSetup => const _Passphrase(setUp: true),
      VaultStatus.needsUnlock => const _Passphrase(setUp: false),
      VaultStatus.offline => const _Offline(),
      VaultStatus.unlocked => ShelfScreen(
        lamplight: lamplight,
        onToggleLamp: onToggleLamp,
      ),
    };
  }
}

/// The quiet title page every account screen is set on: the room, the
/// wax seal, the name, then the screen's own content.
class _Cover extends StatelessWidget {
  const _Cover({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Room(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: WaxSeal(size: 84, semanticLabel: null)),
                    const SizedBox(height: 18),
                    Text(
                      'Quire',
                      textAlign: TextAlign.center,
                      style: QuireTheme.caslon(
                        44,
                        weight: 600,
                        height: 1.1,
                      ).copyWith(color: p.ink),
                    ),
                    const SizedBox(height: 22),
                    const StitchedThread(seed: 41),
                    const SizedBox(height: 26),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An ink-filled primary button.
class _InkButton extends StatelessWidget {
  const _InkButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: p.ink,
        foregroundColor: p.paper,
        disabledBackgroundColor: p.ink.withValues(alpha: 0.35),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        textStyle: QuireTheme.caslon(18, weight: 600),
      ),
      child: Text(label),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.italic = false, this.color});

  final String text;
  final bool italic;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Text(
      text,
      textAlign: TextAlign.center,
      style: QuireTheme.caslon(
        16,
        italic: italic,
        height: 1.5,
      ).copyWith(color: color ?? p.inkSoft),
    );
  }
}

class _SignIn extends StatefulWidget {
  const _SignIn();

  @override
  State<_SignIn> createState() => _SignInState();
}

class _SignInState extends State<_SignIn> {
  var _busy = false;
  String? _error;

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await signInWithGoogle();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e.code == 'web-context-canceled'
            ? null
            : "Couldn't sign in. Check your connection and try again.",
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return _Cover(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Note(
            'A quiet notebook, kept safe online. Sign in so your pages '
            'follow you to any phone.',
          ),
          const SizedBox(height: 28),
          _InkButton(
            label: _busy ? 'Opening…' : 'Sign in with Google',
            onPressed: _busy ? null : _go,
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            _Note(_error!, italic: true, color: p.ink),
          ],
        ],
      ),
    );
  }
}

class _Passphrase extends ConsumerStatefulWidget {
  const _Passphrase({required this.setUp});

  /// True: choose a new passphrase. False: enter the existing one.
  final bool setUp;

  @override
  ConsumerState<_Passphrase> createState() => _PassphraseState();
}

class _PassphraseState extends ConsumerState<_Passphrase> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  var _busy = false;
  var _show = false;
  String? _error;

  static const _minLength = 8;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pass = _first.text;
    if (widget.setUp) {
      if (pass.length < _minLength) {
        setState(() => _error = 'Use at least $_minLength characters.');
        return;
      }
      if (pass != _second.text) {
        setState(() => _error = "The two passphrases don't match.");
        return;
      }
    } else if (pass.isEmpty) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final vault = ref.read(vaultProvider.notifier);
    try {
      if (widget.setUp) {
        await vault.setUp(pass);
      } else {
        await vault.unlock(pass);
      }
    } on WrongPassphrase {
      if (mounted) setState(() => _error = "That isn't it.");
    } on Exception {
      if (mounted) {
        setState(
          () => _error = "Couldn't reach your notebook. Check your connection.",
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(TextEditingController c, String label, {bool last = false}) {
    final p = QuirePalette.of(context);
    return TextField(
      controller: c,
      obscureText: !_show,
      enabled: !_busy,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onSubmitted: last ? (_) => _submit() : null,
      style: QuireTheme.caslon(18).copyWith(color: p.ink),
      cursorColor: p.ink,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: QuireTheme.caslon(
          16,
          italic: true,
        ).copyWith(color: p.inkSoft),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.inkSoft),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.ink, width: 1.6),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final setUp = widget.setUp;
    return _Cover(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            setUp ? 'Choose a passphrase' : 'Open your notebook',
            textAlign: TextAlign.center,
            style: QuireTheme.caslon(24, weight: 600).copyWith(color: p.ink),
          ),
          const SizedBox(height: 12),
          _Note(
            setUp
                ? 'Your pages are locked with it before they leave this '
                      'phone, so not even Quire can read them. You will need '
                      'it on a new phone.'
                : 'Enter your passphrase to open your pages on this phone.',
          ),
          if (setUp) ...[
            const SizedBox(height: 12),
            _Note(
              'If you forget it, no one can open your notes, not even you.',
              italic: true,
              color: p.ink,
            ),
          ],
          const SizedBox(height: 20),
          _field(_first, 'Passphrase', last: !setUp),
          if (setUp) ...[
            const SizedBox(height: 8),
            _field(_second, 'Passphrase again', last: true),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _show = !_show),
              style: TextButton.styleFrom(foregroundColor: p.inkSoft),
              child: Text(
                _show ? 'Hide passphrase' : 'Show passphrase',
                style: QuireTheme.caslon(15),
              ),
            ),
          ),
          if (_error != null) ...[
            _Note(_error!, italic: true, color: p.ink),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          _InkButton(
            label: _busy
                ? (setUp ? 'Locking…' : 'Opening…')
                : (setUp ? 'Lock my notebook' : 'Open'),
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy
                ? null
                : () => ref.read(vaultProvider.notifier).signOut(),
            style: TextButton.styleFrom(foregroundColor: p.inkSoft),
            child: Text('Use another account', style: QuireTheme.caslon(15)),
          ),
        ],
      ),
    );
  }
}

class _Offline extends ConsumerWidget {
  const _Offline();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Cover(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Note(
            "Your notebook can't be reached. Connect to the internet once "
            'to open it on this phone; after that it works offline.',
          ),
          const SizedBox(height: 24),
          _InkButton(
            label: 'Try again',
            onPressed: () => ref.read(vaultProvider.notifier).retry(),
          ),
        ],
      ),
    );
  }
}

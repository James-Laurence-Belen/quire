# Quire

A quiet, private notebook for your phone. Notes look and feel like a well-loved paper notebook: a real shelf of notebooks, loose pages on a desk, wax seals for private pages, and lamplight in the evening.

Google sign-in with encrypted notebook sync through Firebase. The notebook key is
cached in the phone's secure storage; a new phone needs your notebook passphrase.

## Documentation
- [Install on an iPhone / build an iOS IPA](docs/ios-installation.md)
- [Idea brief](docs/idea-brief.md)
- [Design stages 01–15](docs/design/) ([developer handoff](docs/design/15-developer-handoff.md) is the summary)
- [Technical blueprint](docs/technical/01-technical-blueprint.md)

## Development
- Flutter (stable), Android 7.0+ (tested on Android), portrait only.
- Before every commit: `flutter analyze` and `flutter test`.
- The release signing key and `android/key.properties` must **never** be committed. Keep two backups of the key: if it is lost, friends cannot update without uninstalling, which deletes their notes.

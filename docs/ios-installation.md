# Install Quire on your iPhone

An iOS `.ipa` is the equivalent of an Android APK. Apple requires signing and a
provisioning profile before an iPhone can run it. With your **free Apple account**,
the easiest route is to build and install directly from this Mac using Xcode.
You do not need a separately exported IPA for that route.

## 1. Configure Firebase for iOS once

Quire uses Google sign-in and encrypted Firestore sync. Its existing Firebase
project is `quire-6e7eb`; the Android configuration cannot serve as the iOS app
registration. Your notebook passphrase is needed to open existing notes on a
new phone.

1. Open [Quire's Firebase project settings](https://console.firebase.google.com/project/quire-6e7eb/settings/general)
   using a Google account with access to that project. If access is denied, ask
   its owner to grant your account access under **Users and permissions**.
2. Under **General → Your apps**, select **Add app → iOS** (or select the existing
   iOS app if one already has the matching bundle ID).
3. Use the bundle ID **`io.github.jameslaurencebelen.quire`** and nickname **Quire iOS**.
   You can leave the App Store ID empty for personal installation.
4. Check **Authentication → Sign-in method → Google** is enabled. Download the
   iOS **GoogleService-Info.plist** from project settings after enabling Google.
   This is app configuration, not a signing certificate or Google password.
5. In Terminal, from the `quire` project folder, run:

   ```sh
   python3 scripts/configure_ios.py ~/Downloads/GoogleService-Info.plist
   flutter pub get
   ```

   Or save the file directly as `ios/Runner/GoogleService-Info.plist`, then run
   `python3 scripts/configure_ios.py` without an argument. The helper checks the
   project and bundle ID, copies the Firebase file, and registers the Google
   login callback in `Info.plist`. Xcode already includes the Firebase file in
   the app's resources. No manual Firebase SDK installation is needed.

If using the Firebase CLI, `firebase login:add` can add the correct Google
account, and `firebase login:use YOUR_GOOGLE_EMAIL` selects it for this project.
Check access with `firebase apps:list --project quire-6e7eb`. A `403` means the
selected account lacks permission; logging in again as the same account will
not grant it access. The console/download method above does not require the CLI.

## 2. Connect and prepare your iPhone 17 Pro Max

1. Open Xcode once and finish any first-launch component installation. Use an
   Xcode version that supports the iOS version installed on your phone.
2. Connect the unlocked iPhone to this Mac with a USB-C data cable. Accept
   **Trust This Computer** and enter your iPhone passcode if prompted.
3. In Xcode, open **Window → Devices and Simulators** and let pairing finish.
4. On the iPhone, enable **Settings → Privacy & Security → Developer Mode**,
   restart when prompted, and confirm enabling it after restart. If the setting
   is absent, pair with Xcode first.

## 3. Select your free signing account

1. In Xcode, open **Settings → Apple Accounts** and sign in with your Apple account.
2. From Terminal in the `quire` folder, open the workspace:

   ```sh
   open ios/Runner.xcworkspace
   ```

3. Select the blue **Runner** project, then **TARGETS → Runner → Signing & Capabilities**.
4. Leave **Automatically manage signing** enabled and choose your **Personal Team**.
   Apply the team to all build configurations (Debug, Profile, Release).
5. Keep bundle ID `io.github.jameslaurencebelen.quire` if Apple allows it for your
   team. If Xcode reports it is unavailable, choose your own unique bundle ID in
   all Runner configurations, register that exact ID as another iOS app in the
   same Firebase project, download its plist, and rerun the setup helper.

The project uses iOS 15 or newer, Swift Package Manager for supported plugins,
and Keychain entitlements for the encrypted notebook key. If Flutter reports
that a dependency requires CocoaPods, install CocoaPods following the
[Flutter iOS setup guide](https://docs.flutter.dev/platform-integration/ios/setup)
and retry; Flutter generates and installs the required pods.

## 4. Install a release build you can open from the Home Screen

With the iPhone connected and unlocked, run from `quire`:

```sh
flutter devices
flutter run --release -d YOUR_IPHONE_DEVICE_ID
```

Replace `YOUR_IPHONE_DEVICE_ID` with the identifier printed for your physical
iPhone. Xcode may prompt to allow access to your signing key. If the phone asks
you to trust the developer, use **Settings → General → VPN & Device Management**
and trust your developer entry.

Once installed, open Quire, sign in with Google, and enter your existing notebook
passphrase (or set one up for a new account). Check that a note survives closing
and reopening the app. After deployment finishes, press `h` in the Flutter
terminal for controls and `d` to detach; you can disconnect the cable and launch
the release app from its Home Screen icon.

You can also use Xcode's Run button. For independent Home Screen use, set
**Product → Scheme → Edit Scheme → Run → Build Configuration → Release** and
uncheck **Debug executable**, select your connected iPhone, then Run.

**Free-account expiration:** Apple's Personal Team provisioning profiles expire
after **7 days**. Reconnect and repeat the release install to renew the app.
Keep the same signing team and bundle ID when updating. You do not need to
uninstall it first. See [Apple's Personal Team limits](https://developer.apple.com/help/account/basics/about-your-developer-account).

## If you later need an actual signed IPA

For a paid Apple Developer team, configure signing first and register the
destination iPhone with the team. Then use a development export:

```sh
flutter build ipa --release --export-method development
```

On success, the archive is under `build/ios/archive/` and the signed IPA under
`build/ios/ipa/`. In Xcode's **Window → Devices and Simulators**, select the paired
iPhone and use **+** under Installed Apps to select the IPA. Its provisioning
profile must include that iPhone. Developer Mode must be enabled.

For TestFlight, use an App Store distribution export and App Store Connect;
that requires paid membership and additional distribution setup. Simply
AirDropping an IPA or opening it in Files does not install it.

`flutter build ios --release --no-codesign` only checks compilation and produces
an unsigned `.app`; it does **not** produce an installable IPA.

References: [Flutter iOS release guide](https://docs.flutter.dev/deployment/ios),
[Apple device deployment](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices),
[Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device),
[Google sign-in iOS configuration](https://pub.dev/packages/google_sign_in_ios).

## Regenerate the Quire app icon

The iOS icon uses Quire's existing wax-seal artwork and bundled font. From the
project root, render the artwork and package the required opaque PNG sizes:

```sh
flutter test tool/make_icon_test.dart
python3 -m venv /tmp/quire-icon-tools
/tmp/quire-icon-tools/bin/python -m pip install Pillow
/tmp/quire-icon-tools/bin/python tool/make_icon.py --platform ios
```

Rebuild and reinstall the app to update its Home Screen and search icon. The
generator also supports `--platform android` or `--platform all`.

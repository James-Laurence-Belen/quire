#!/usr/bin/env python3
"""Apply a real Firebase Apple configuration; no third-party Python packages needed."""

import argparse
import plistlib
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def configure(source: Path, root: Path = ROOT) -> None:
    config = plistlib.loads(source.read_bytes())
    required = (
        "API_KEY", "GOOGLE_APP_ID", "GCM_SENDER_ID", "PROJECT_ID",
        "BUNDLE_ID", "CLIENT_ID", "REVERSED_CLIENT_ID",
    )
    missing = [key for key in required if not isinstance(config.get(key), str)
               or not config[key].strip()]
    if missing:
        raise ValueError(
            f"Firebase plist is missing: {', '.join(missing)}. "
            "Enable Google in Firebase Authentication → Sign-in method, then "
            "download the iOS GoogleService-Info.plist again."
        )

    project = (root / "ios/Runner.xcodeproj/project.pbxproj").read_text()
    bundle_ids = set(re.findall(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);', project))
    bundle_ids = {value.strip('"') for value in bundle_ids}
    bundle_ids = {value for value in bundle_ids if not value.endswith('.RunnerTests')}
    if bundle_ids != {config["BUNDLE_ID"]}:
        raise ValueError(
            f"Firebase bundle ID {config['BUNDLE_ID']} does not match all Runner "
            f"configurations: {', '.join(sorted(bundle_ids))}. Register the exact "
            "Xcode bundle ID in Firebase and download its plist."
        )
    if config["PROJECT_ID"] != "quire-6e7eb":
        raise ValueError("Use Quire's existing Firebase project: quire-6e7eb.")
    if not config["GOOGLE_APP_ID"].startswith("1:664805064237:ios:"):
        raise ValueError("Expected an iOS Firebase app registered to Quire's project.")
    client = config["CLIENT_ID"]
    if not client.endswith(".apps.googleusercontent.com"):
        raise ValueError("CLIENT_ID is not a Google OAuth client ID.")
    if config["REVERSED_CLIENT_ID"] != '.'.join(reversed(client.split('.'))):
        raise ValueError("REVERSED_CLIENT_ID does not match CLIENT_ID.")

    info_path = root / "ios/Runner/Info.plist"
    info = plistlib.loads(info_path.read_bytes())
    info["GIDClientID"] = client
    # Replace only our own URL registration, preserving any unrelated schemes.
    url_types = [item for item in info.get("CFBundleURLTypes", [])
                 if item.get("CFBundleURLName") != "google-sign-in"]
    url_types.append({
        "CFBundleURLName": "google-sign-in",
        "CFBundleTypeRole": "Editor",
        "CFBundleURLSchemes": [config["REVERSED_CLIENT_ID"]],
    })
    info["CFBundleURLTypes"] = url_types
    destination = root / "ios/Runner/GoogleService-Info.plist"
    destination.write_bytes(plistlib.dumps(config, sort_keys=False))
    info_path.write_bytes(plistlib.dumps(info, sort_keys=False))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "plist", nargs="?", type=Path,
        default=ROOT / "ios/Runner/GoogleService-Info.plist",
        help="Downloaded iOS GoogleService-Info.plist (defaults to ios/Runner).",
    )
    args = parser.parse_args()
    try:
        configure(args.plist.expanduser())
    except (OSError, ValueError, plistlib.InvalidFileException) as error:
        parser.exit(1, f"iOS setup failed: {error}\nSee docs/ios-installation.md.\n")
    print("iOS Firebase and Google sign-in configured. Next: open ios/Runner.xcworkspace")


if __name__ == "__main__":
    main()

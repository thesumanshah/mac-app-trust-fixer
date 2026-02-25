# mac-app-trust-fixer

CLI script to remove macOS quarantine flags, clean metadata, and re-sign downloaded apps flagged as malware by Gatekeeper.

## Setup

```bash
chmod +x fix_app_trust.sh
sudo mv fix_app_trust.sh /usr/local/bin/fix_app_trust
```

## Usage

```bash
# Pick from a menu
fix_app_trust

# Or target directly
fix_app_trust /Applications/SomeApp.app
```

## What it does

- Strips quarantine extended attributes (`xattr -cr`)
- Removes `._*` and `.DS_Store` metadata files
- Re-signs the app bundle with an ad-hoc signature (`codesign --force --deep --sign -`)

## Requirements

- macOS
- `sudo` privileges

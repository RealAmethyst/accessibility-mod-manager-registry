# How to get your plugin listed

This document explains how to apply to have your accessibility mods listed
in the Accessibility Mod Manager.

## Requirements your plugin must meet

1. **HTTPS only.** Every URL in your plugin's `index.json` (package URLs,
   changelog URLs, website) must be HTTPS. The manager rejects HTTP at
   parse time.
2. **SHA256 hashes** for every package release in your `index.json`.
3. **Allowlisted manifest actions only.** Your `manifest.json` may use
   `copyFile`, `copyFolder`, `replaceFile`. Anything else (script
   execution, arbitrary code) is rejected by the manifest parser, period.
4. **2FA on the GitHub account that owns your plugin repo.** Required.
5. **A working `index.json`** at a stable HTTPS URL — typically a GitHub
   Release artifact like
   `https://github.com/<you>/<your-plugin-repo>/releases/latest/download/index.json`.

## Application process

1. Open an issue using the **Plugin Application** template.
2. The maintainer reviews:
   - Your repo / package contents (sanity check, no obvious malware).
   - Your `index.json` (parses correctly, all URLs HTTPS, SHA256 present).
   - Your manifest format compliance.
3. If approved, your entry is added to `plugin-registry.json` and a new
   release is published. Users see your plugin on their next refresh.

## After listing — your autonomy

Once listed, you control your plugin's content yourself. You can:

- Add new games to your `index.json`.
- Publish new mod versions.
- Change package hosting locations (move from GitHub to your own server,
  add a CDN, etc.) — as long as URLs stay HTTPS.

You don't need permission for any of that. The manager re-fetches your
`index.json` whenever a user refreshes.

You **do** need to coordinate with the maintainer if:

- You want to change your plugin id, display name, or the URL of your
  `index.json` itself (since those live in the signed registry).
- You want to be removed from the registry.

## Removal policy

A plugin may be removed from the registry for:

- Shipping malware or otherwise harmful content.
- Repeated breaking changes that destabilize users' installs.
- Hosting URLs going down for an extended period with no fix.
- Author request.

Removal does not uninstall already-installed mods on user machines.

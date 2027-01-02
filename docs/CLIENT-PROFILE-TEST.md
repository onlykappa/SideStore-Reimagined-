# Controlled client-identity test in build 12

## Why this test

The user reports that after resetting the -45061 provisioning error, login now
returns -20970 again. Source inspection confirms the reset clears Keychain.adiPb
and AnisetteDataManager's in-memory cache. This does not establish the cause of
Apple's init rejection, and repeated provisioning resets are not recommended.

Build 12 logs show presence and agreement of the app identity fields, not that
Apple accepts the chosen values. Our defaults are SideStore's own name/bundle.
The working iLoader/isideload implementation uses the following identity values:

- `X-Apple-Client-App-Name` and `cpd.capp`: `Xcode`
- `X-Apple-I-Client-Bundle-Id`: `com.apple.dt.Xcode`

Evidence:
https://github.com/nab138/isideload/commit/476ca113
https://github.com/nab138/isideload/commit/d5c6e65d

This is an interoperability test of those two configured identity values. It
is not evidence that either is the root cause, does not match every iLoader
request field, and does not modify cryptography, passwords, or verification.

## Existing app setting, no new binary required

Open Settings → User Customizations → SideSign Client Configuration → Raw JSON.
Under `grandSlam`, change only the string values of:

- `clientAppName` → `Xcode`
- `clientBundleID` → `com.apple.dt.Xcode`

Preserve all other fields and JSON punctuation. Tap **Save Raw JSON**, leave the
configuration screen, force-close/reopen SideStore, and retry once on the same
server. Record the result, especially whether 2FA is reached. If it fails, export
a fresh console log. Do not repeatedly retry or change servers during this test.

## Known settings UI limitation

The original interactive SideSign view model does not retain the two new
identity fields in its state. `Save Overrides` reconstructs GrandSlam with their
defaults and would overwrite this test. Raw JSON save directly decodes and saves
the full config, so use **Save Raw JSON** and exit without **Save Overrides**.
Re-entering the view can display reconstructed defaults even when the stored
JSON differs. A later interactive-view fix should preserve these fields and
include a config round-trip check; avoid relying on that display as runtime proof.

The raw user logs and all provisioning credentials remain excluded from Git.

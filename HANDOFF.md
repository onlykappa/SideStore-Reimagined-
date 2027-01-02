# SideStore Reimagined — team handoff

## Experimental auth follow-up branch

Read `docs/LOGIN-INIT-FAILURE.md` first on this branch. The active dependency patch
is now `patches/sidesign-identity-followup.patch`; the original PR 15 diff is
retained separately for attribution and comparison. Build 11 succeeded but its
live login still failed at Apple's init request. This branch tests matching
client metadata and adds privacy-conscious request-shape diagnostics. It has
not been confirmed to fix login on a device.

## Goal

Restore Apple Account sign-in after error -20970 and retain SideStore's existing
on-device install/refresh workflow. This is an unofficial personal fork, not an
upstream release. Free Apple accounts still require renewal within seven days.

Repository: https://github.com/onlykappa/SideStore-Reimagined-

## Implementation

- Base SideStore commit: `a6cb0e7b` on `develop`.
- SideSign remains pinned to `752d1ef602aa792a432ffa1e71646dc1ecf7363c`.
- `patches/sidesign-20970.patch` vendors the exact source changes from
  https://github.com/SideStore/SideSign/pull/15 at
  `963bb456041407535948aed989185cce8c129073` (author: yololippy).
- The patch sends SideStore's app name and bundle identity with login requests,
  retains configurable defaults, and decodes older saved settings compatibly.
  It does not change the authentication cryptography or bypass Apple signing.
- `scripts/reimagined/prepare-dependencies.sh` checks the dependency revision,
  applies the patch reproducibly, and accepts an already-applied patch.
- The submodule is intentionally dirty after preparation. The patch is the
  versioned source of truth: do not commit a private, unpushed submodule SHA.
- `SafeDiagnostics` is a separate actor-backed JSONL event log. It records only
  UTC time, a random operation/attempt ID, fixed stage/outcome enums, and an
  optional numeric error code (Apple codes and Anisette HTTP status are preserved). Two files are capped at 256 KiB each, plus one
  replaceable export. The directory is excluded from backups.
- Sign-in, Anisette, Apple auth, 2FA requests, provisioning, and app operations
  produce events. No credentials, raw errors, headers, device IDs, server URLs,
  or user-installed app identifiers enter this diagnostic API.
- Existing upstream raw console logs remain separate and may contain sensitive
  details. Use **Export Safe Diagnostics**, not raw console export, for support.
- Upstream workflows were moved to `.github/upstream-workflows/` as references.
  This fork does not run their upstream release, issue, or cross-repo automation.

## Findings from the user's three supplied logs

Raw files are deliberately not committed. See `docs/LOG-FINDINGS.md` for the
sanitized timeline. The previous session expired before repeated new sign-in
failures. There are also independent Anisette 503 Busy / -45061 provisioning
errors. The local VPN becomes reachable later, so VPN troubleshooting alone
does not explain the repeated Apple -20970 response.

## Build and installation

1. Clone this repo with recursive submodules.
2. On macOS with a sufficiently recent Xcode (upstream uses 27.2), run:

   ```sh
   bash scripts/reimagined/prepare-dependencies.sh
   swift test --package-path Dependencies/SideSign --filter GrandSlamHeadersTests
   brew install ldid
   make build fakesign ipa
   ```

3. Alternatively, use **Actions → Build SideStore Reimagined → Run workflow**.
   This workflow requests the `xcode-27` runner label and Xcode `27.2`, matching
   upstream. It needs no Apple credentials or signing secrets. A runner with
   that label must be available to this repository.
4. Download the `SideStore-Reimagined-<run>` artifact, extract its IPA on Windows,
   and sign/install with iLoader. The packaged IPA is not Apple-signed and must
   be signed for the user's account/device by the installer.
5. Back up important app data first. Preserve the same account and bundle IDs
   for a potential in-place update, and do not delete the current installation.
   Data preservation must be tested; it is not guaranteed by this fork.

## Diagnostics for testers

Open SideStore's existing console log screen, open its ellipsis menu, and choose
**Export Safe Diagnostics**. **Clear Safe Diagnostics** removes stored events and
the previous export. Nothing uploads automatically. Events are recorded locally
by default. An attempt UUID is random per credential submission and is not a
device/account identifier. App operation IDs are separately random.

## Validation and release gates

See `docs/PROGRESS.md` for the current verified state. Do not call login fixed
until a physical device completes all of the following:

- Existing saved header settings load after upgrade.
- Correct password proceeds through 2FA and account/team setup.
- Wrong password, cancelled 2FA, server busy, and missing VPN fail cleanly.
- Device registration and certificate provisioning finish on Wi-Fi + LocalDevVPN.
- An installed test app refreshes and opens, then SideStore refreshes itself.
- Saved session works after relaunch, followed by a later background refresh.
- Safe export contains only its allowlisted event schema; clear and rotation work.

The provided header tests cover request construction and legacy decoding without
contacting Apple. Standalone diagnostic tests cover schema, bounds, clearing, and
write failure. CI build/test success alone cannot validate live Apple login.

## Team task

Review this fork's diff, inspect the Actions result, resolve any toolchain/build
failures, and test on a device before distributing an IPA. Keep raw personal logs,
Apple credentials, pairing files, certificates, and keys out of Git and Actions.
Retain upstream license/attribution and the source for any distributed binary.
Do not submit automated PRs/issues/comments to the upstream SideStore project.

## Copy/paste handoff for the main team

> Continue the personal fork at https://github.com/onlykappa/SideStore-Reimagined-
> on `develop`. Read HANDOFF.md, docs/PROGRESS.md, and the fork-specific AGENTS.md.
> The reviewed login patch and safe diagnostics are committed. Check the latest
> Build SideStore Reimagined Actions run; fix compile/test/archive failures if
> needed, then deliver the IPA and coordinate physical-device testing of login,
> 2FA, app refresh, self-refresh, and session retention. Keep changes in this
> fork. Never commit credentials, raw personal logs, pairing files, or keys, and
> do not post to the upstream project. Report verified results and remaining
> failures separately.

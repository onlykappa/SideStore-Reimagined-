# Progress

## Latest device result

**The user reports successful sign-in in build 12.** The final change was setting
Anisette Serial Number to `C02000010000`, saving it, resetting adi.pb with headers
preserved, and restarting on the same server. See `docs/WORKING-CONFIGURATION.md`
for the full reported sequence and its limits.

App refresh, SideStore self-refresh, session retention, and background refresh
remain pending. The older failure reports below are historical observations.

## Current experimental branch

- Branch: `fix/auth-identity-payload`, based on build 11 source `a1da68ce`.
- Build 11 produced an IPA, but the user reports -20970 on the phone.
- The new console capture shows four successful Anisette fetches followed by
  four init-stage Apple rejections; no password-proof completion or 2FA.
- Follow-up source and tests are prepared; see `docs/LOGIN-INIT-FAILURE.md`.
- Verified locally: fresh patch applicability, migration from the first patch,
  repeatable preparation, byte-for-byte patch/source agreement, shell syntax,
  and whitespace. Native Swift tests and the app archive/IPA build have passed.
- The owner approved proceeding with the working Intel setup used by build 11.
  The experimental build has been dispatched on `fix/auth-identity-payload`.
  It uses `macos-15-intel` and the image's latest stable Xcode, matching build 11.
  Follow the branch's latest Actions run for native test/archive results.

The sections below retain earlier project history.

## Prepared locally

- Reviewed supplied logs and saved a sanitized findings document.
- Reviewed SideSign PR 15 and stored its exact patch with upstream attribution.
- Added reproducible, revision-checked patch preparation.
- Added bounded, allowlisted diagnostic events and explicit export/clear UI.
- Added a fork-specific hosted macOS build and artifact workflow.
- Added team handoff and physical-device validation gates.

## Verified locally

- Patch applies to the pinned SideSign dependency.
- A second preparation run detects the patch without applying it again.
- Git whitespace and shell syntax checks pass.
- Workflow structure and raw-log exclusion checks pass.
- Stored patch matches the exact upstream diff (including tests), SHA-256:
  `fc89fab3544fa216137d821281ae6cf187848f5466435c6d27461264f8665679`.
- Source and docs pushed to the owner's `develop` branch.
- Latest Mac build: https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53189398281
  (queued at last observation).

The current source checkpoint is `88afc067`. An earlier queued run was
superseded when the diagnostic error-code improvements were pushed.

## First Mac run results

- The standalone safe-diagnostics tests passed under Swift 6.
- SideSign login-header and legacy-settings tests passed.
- Packaging failed because upstream's non-phony `build` target was shadowed by
  the `build/` directory created for test output. Make skipped compilation, then
  ldid could not find the app binary.
- Build/packaging targets are now explicitly phony. A local dry run with an
  existing `build/` directory confirms the archive command is invoked.
- Replacement run `53186896713` is queued for a GitHub-hosted Mac. No IPA
  artifact exists yet; source changes and verification results are saved here.

## Pending

- GitHub workflow execution and a successful macOS compile/test/archive.
- Physical-device login, 2FA, registration, app refresh, and self-refresh.
- Session retention and subsequent background refresh.

This Linux workspace has no Xcode or Swift compiler. No IPA or successful device
login is claimed until its corresponding validation is recorded here.

## Requested toolchain update

- Workflow now requests `runs-on: xcode-27` and Xcode `27.2`, matching upstream
  as requested by the owner.
- YAML parsed successfully and both exact values were verified locally.
- The next run must confirm runner assignment, compilation, and packaging.

## Runner failure diagnosis

- Run `53186896713` ended before any build steps ran. GitHub's annotations say:
  "The job was not acquired by Runner of type hosted even after multiple attempts"
  and "Due to capacity constraints, jobs targeting macOS arm64 runners may
  experience longer queue times."
- This is a runner acquisition failure, not a Swift compile or packaging result.
- Run `53189398281`, using the owner's requested `xcode-27` label and Xcode
  `27.2`, is queued with no runner assigned at last observation.
- Listing this fork's self-hosted runners returns HTTP 403 from the connected
  integration, so access to an `xcode-27` runner cannot be verified here.
- Upstream runner labels do not themselves grant this fork access to upstream
  private runners. Keep the requested settings until the owner chooses otherwise.

## Experimental build in progress

- Run: https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53222920896
- Source checkpoint: `6ba1c82b3010ab81ce132b282e795cec20546fb8`.
- Runner assigned and patch applied successfully.
- Safe-diagnostics tests and expanded login-request tests passed on the Mac.
- Packaging tools / app archive / artifact upload still pending at this checkpoint.
- No claim of live Apple login success; the next IPA requires phone testing.

## Build 12 completed successfully

- Run `53222920896` succeeded in about 20 minutes.
- All seven login-request tests passed, along with the safe-diagnostics checks.
- Xcode reported `ARCHIVE SUCCEEDED`; fake signing, IPA ZIP integrity checking,
  checksum generation, and artifact upload completed successfully.
- Download: https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53222920896/artifacts/18435681321
- Artifact: `SideStore-Reimagined-12` (ZIP containing the IPA and SHA256SUMS).
- Build source: `6ba1c82b3010ab81ce132b282e795cec20546fb8`.
- The Cloud CLI artifact download returned a transport error. Local binary
  inspection was not completed; the GitHub artifact remains the delivery path.
- Physical-device sign-in and refresh are still unverified for this candidate.
  Install/sign the IPA with iLoader and retry sign-in once. If it fails, the
  new `AuthIdentity-v2` console line reports presence/matching booleans without
  revealing the actual identity values or credentials.

## Provisioning reset and client-profile follow-up

- The user clarified that the error after reset is -20970, not -45061.
- Verified source path: Reset adi.pb clears the saved ADI blob and memory cache.
- Compared app identity metadata with iLoader's documented isideload fixes.
- Prepared a two-value Raw JSON test in the existing build, preserving all other
  settings and provisioning state; see `docs/CLIENT-PROFILE-TEST.md`.
- This is a pending device test, not a confirmed authentication fix.

## New community evidence

The Raw JSON client-name/bundle test also failed according to the user. Newer
SideInstaller 2.7.5 release notes and merged PR 297 describe retired shared serial
handling and migration as their January 1 fix. That cause is not yet verified for
this phone; requested only the displayed serial category. See
`docs/COMMUNITY-FOLLOWUP.md` for sources and the current limits.

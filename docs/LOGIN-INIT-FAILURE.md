# Build 11 follow-up: login rejected at init

## Evidence from the newly supplied console capture

The raw log is private and excluded from Git. Four attempts each show:

1. Successful retrieval of Anisette data from the configured server.
2. The Apple authentication init request being sent.
3. An Apple error response of -20970.

There is no password-proof completion or 2FA step in these attempts. The tunnel
is repeatedly reachable. The only mention of 503 in this capture is historical
release-note text; there is no new HTTP 503 failure in its sign-in attempts.
This does not establish why Apple rejected init or whether the Anisette data was
acceptable to Apple. It does narrow the failed stage and does not support
resetting pairing as the first response.

The user confirms installing artifact `SideStore-Reimagined-11`, from successful
run https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53217884479
at source `a1da68cea6e05933714ff7c50de0006b6a36858a` on `build-intel15`.
That build includes the original PR 15 patch. It did not fix this device's login.

## Experimental follow-up on this branch

The original patch adds app identity to HTTP headers. It does not add a matching
app name to the `cpd` client metadata. Related upstream proposals include that
field, so this branch tests that interoperability hypothesis using SideStore's
own configured app identity. It does not identify as Xcode or change any
cryptographic operation, password handling, Anisette state, or pairing data.

- `patches/sidesign-20970.patch` remains the original reviewed PR 15 diff.
- The active `patches/sidesign-identity-followup.patch` includes that diff plus
  a matching `cpd.capp` field whenever an existing `cpd` dictionary and a nonempty
  configured app name are present. Disabling the app name preserves caller data.
- Non-identity metadata is preserved; no client dictionary is manufactured for
  requests without one.
- A new `AuthIdentity-v2` console line records only fixed operation/profile
  labels and booleans for header presence and body/header app-name agreement.
  It never prints identity values, credentials, raw headers, or request bodies.
  Full verbose logging is not required to see this line.
- Tests cover all three auth request kinds, matching custom identity, preserving
  unrelated metadata, disabled identity, and absent `cpd`.

This is a test candidate, not a confirmed fix. The first device retry must show
the new marker, its presence/matching flags, and the resulting failure stage or
successful 2FA transition. A green build alone does not validate Apple login.

## Candidate delivery

Build 12 passed all seven request tests and produced the experimental IPA:
https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53222920896/artifacts/18435681321

The ZIP contains `SideStore-Reimagined.ipa` for signing/installing with iLoader.
This is ready for a device test, not a confirmed live-login fix.

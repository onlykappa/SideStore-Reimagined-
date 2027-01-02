# Build 11: live sign-in still fails

## Verified build evidence

- GitHub run: https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53217884479
- Source commit: `a1da68cea6e05933714ff7c50de0006b6a36858a`.
- Run conclusion: success; the archive succeeded and artifact
  `SideStore-Reimagined-11` exists (artifact ID `18433876728`).
- The workflow ran the login-patch preparation and header tests successfully.
- This successful build is from the team's build branch; do not overwrite that
  branch or change its runner/toolchain without reviewing its current workflow.

## User-reported device result

The user confirms installing artifact `SideStore-Reimagined-11`. On-device login
first returned HTTP 503, then -20970. This is a live report, not an independently
verified trace. The proposed app-identity patch alone has not resolved login on
this device. Do not continue assuming the user is running the unpatched app.

## Next evidence needed

Reproduce once in that installed build and export Safe Diagnostics from the
console screen's ellipsis menu. Obtain the active Anisette server/on-device
settings, rather than the server-catalog JSON. Determine which stage emitted
503 and -20970 before making another configuration or source change.

Keep the existing private pairing material out of Git and diagnostic exports.

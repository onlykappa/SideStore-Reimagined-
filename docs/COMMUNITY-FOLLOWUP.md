# Community follow-up after the Raw JSON test failed

The user reports that changing the client app name/bundle in build 12 did not
resolve -20970. This is a user-reported result; the outgoing values have not yet
been checked in a subsequent trace. Do not describe that configuration as a fix.

## Current published workarounds and reported successes

- iLoader v2.4.9 release notes: "Patch for -20970".
  https://github.com/nab138/iloader/releases/tag/v2.4.9
  This is a desktop signing/refresh option, not restoration of SideStore login.
- A user reports using SideInstaller from LiveContainer to renew apps on-device,
  while SideStore's own login remains broken:
  https://github.com/SideStore/SideStore/issues/1861#issuecomment-8148187540
- SideInstaller v2.7.5 now publishes a more specific fix for January 1's error:
  https://github.com/FrizzleM/SideInstaller/releases/tag/v2.7.5
  Its release notes attribute the regression to Apple's rejection of an old
  shared provisioning serial, and say the new version updates both its own
  provisioning and SideStore installation handoff.
- Merged implementation and provisioning-state migration:
  https://github.com/FrizzleM/SideInstaller/pull/297
  It replaces retired shared `C02000000000` with `C02000010000`, skips cached
  identities using the retired value on full sign-in, and preserves already
  authenticated developer-token sessions and manually configured serials.
  It reports that its client identifies as SideInstaller, not Xcode. Thus the
  Xcode identity values are not established as a universal requirement.
- Some users report success with SideSign PR 15 alone, including a tester on
  iOS 27.2.1, but our two device-tested candidates have not resolved this case:
  https://github.com/SideStore/SideSign/pull/15#issuecomment-8197284788

## Limits and next evidence

The SideStore code's UI serial placeholder is `0`; the actual effective request
serial can come from Anisette data or a saved override. The existing privacy-safe
markers do not reveal it. The shared-serial diagnosis is therefore not yet proven
for this user's phone. Ask only for the displayed serial category (retired shared
value / blank or zero / another value), not a personal serial or provisioning keys.
Do not infer that fetching public v3 metadata proves live sign-in works.

Using the published updated installer is the most concrete reported workaround
currently available. A fork change should inspect effective serial/provisioning
state and reproduce the validated migration, rather than add further unverified
client-name changes or repeatedly reset the user's account.

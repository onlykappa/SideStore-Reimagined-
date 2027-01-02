# Working sign-in configuration — user-reported success

The user reports successful sign-in after the following final change in build 12:
set the Anisette serial override to `C02000010000`, save it, reset adi.pb while
keeping headers, then restart SideStore and retry on the same selected server.
This is a device result reported by the user, not an independently captured
successful authentication trace. App refresh and self-refresh are not yet tested.

## Reproduction record

- IPA: `SideStore-Reimagined-12`.
- Build source: `6ba1c82b3010ab81ce132b282e795cec20546fb8`.
- Artifact: https://github.com/onlykappa/SideStore-Reimagined-/actions/runs/53222920896/artifacts/18435681321
- All seven login-request tests, safe-diagnostics checks, archive, IPA integrity
  checking, and upload passed before the device test.
- Before the final change, the user reported -20970 even after the client-name
  and bundle change. Prior logs confirmed init rejection and separately captured
  Anisette server-busy errors.

## Settings used in the reported sequence

1. In **SideSign Client Configuration → Raw JSON**, the user was instructed to
   set `grandSlam.clientAppName` to `Xcode` and `grandSlam.clientBundleID` to
   `com.apple.dt.Xcode`, then use **Save Raw JSON**. That change alone was reported
   unsuccessful. Its effective values were not separately logged at final success.
2. In **Anisette Client Configuration**, set **Serial Number** to
   `C02000010000` and use **Save Overrides** on that Anisette page.
3. Use **Reset adi.pb**, with **Keep Headers checked** to retain the new profile.
4. Force-close and reopen SideStore and retry once, keeping the same server.
5. The user then reported: sign-in worked.

The provider selected at the final successful attempt was not explicitly
confirmed. Do not guess it or claim this works on every provider/account.

## Interpretation and next tests

The successful last step is consistent with the retired shared-serial issue
reported in SideInstaller v2.7.5 and iLoader v2.4.9. Both serial configuration and
provisioning reset changed in that step, so this is not a controlled demonstration
that one field alone caused or fixed the rejection.

Next verify: refresh one installed app and open it, refresh SideStore itself,
relaunch and confirm session retention, then observe a later background refresh.
Keep the working profile while testing. No further code/default changes were
made as part of recording this success.

The interactive **SideSign** Save Overrides UI still does not retain the two
new identity fields. Use its Raw JSON path for those fields; the **Anisette**
Save Overrides button retains the serial field correctly. Preserve the working
settings until this separate UI issue is fixed and validated.

No credentials, device identifiers, pairing files, or raw private logs are
included here. The settings above are public client-profile metadata.

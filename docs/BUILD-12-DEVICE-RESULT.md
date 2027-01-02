# Build 12 device result: init still rejected

## Sanitized findings

The newly supplied console log contains `AuthIdentity-v2` at the init request:

- `appNamePresent=true`
- `bundleIDPresent=true`
- `cpdAppMatches=true`
- `profile=mac-os-x`

Anisette data retrieval succeeded for that attempt. Apple then returned -20970
at init. No password-proof completion or 2FA followed. The new code is running,
but the additional matching app-name field has not resolved login on this device.
The marker establishes the request builder's state, not Apple's acceptance of
its metadata or the validity of the supplied Anisette data.

Two later attempts failed earlier: the configured Anisette provider returned
HTTP 503 with a server-busy response. These are distinct failure stages.

## Read-only provider check

From the Cloud environment, GET `/v3/client_info` returned HTTP 200 and expected
v3 metadata keys at ani.sidestore.app, ani.sidestore.zip, and new.ani.sidestore.io.
The Mac ADI endpoint returned HTTP 403 from this client. These checks do not test
phone connectivity, provisioning, or Apple authentication.

## Next controlled device test

Select **SideStore (.app)** in **Settings → Anisette Servers**, force-close and
reopen SideStore, and retry once. This tests an alternate supported provider
instead of the provider that returned Busy. It is not a confirmed -20970 fix.
Record the resulting error/stage before making further code or state changes.
Do not reset pairing or credentials based on this trace.

The raw log is retained only in the ignored local private-inputs directory.

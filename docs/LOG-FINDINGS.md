# Sanitized log findings

Reviewed the three user-supplied console captures from 2026-12-31 and 2027-01-01.
No raw log lines, credentials, account IDs, device IDs, or pairing data are saved
in this repository.

1. Dec 31: existing Apple developer session returns expired-session errors.
2. Early operations also encounter a disconnected local VPN. Later the tunnel
   endpoint repeatedly becomes reachable. This is separate from Apple login.
3. Jan 1: SideStore's new Anisette endpoint returns HTTP 503 Busy on some attempts.
4. New Apple authentication repeatedly returns -20970 after reaching the auth
   endpoint. This matches upstream issue 1861 and the request-identity patch.
5. Switching Anisette state also produces -45061, requiring reprovisioning for
   that server/profile. The identity-header patch does not promise to repair it.

These observations support testing the patch; they do not prove it will resolve
every failure in this environment. Never repeatedly reset pairing or alter
authentication identities without capturing which stage actually failed.

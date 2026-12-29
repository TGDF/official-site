# Admin Sign-In

Administrators sign in with passkeys only. A passkey asks for the device's fingerprint, face or PIN, so one passkey is both factors, and no password exists to guess or reuse.

```
enrollment link ──▶ register passkey ──▶ sign in with passkey ──▶ admin
```

## Default Domain

Passkeys belong to `Settings.site.default_domain`, which is the WebAuthn relying party ID. Every passkey page lives there, and the session cookie covers its subdomains, so one sign-in opens every year's admin.

| Page | Host |
|---|---|
| Sign-in, enrollment link, passkey check, passkey registration | Default domain; a GET elsewhere redirects there |
| Agent approval | Default domain; 404 elsewhere |
| Admin content | Any host; after sign-in the administrator returns to it |

Turbo cannot follow a redirect to another host, so a Turbo visit gets a page asking for a full reload instead. A change submitted as a form redirects to a page on its own host, which then moves to the default domain.

## Passkeys

An administrator may hold several passkeys, one per device or password manager, and lists them under 通行金鑰 in the account menu. Each can be renamed, and shows when it last signed in or passed a passkey check. The admin opens only to an administrator holding at least one; anyone else reaches only registration and sign-out.

| Rule | Reason |
|---|---|
| The last passkey cannot be deleted | The administrator would lock themselves out |
| `webauthn_id` never changes | A device registering again replaces its passkey instead of adding one |
| `session_token` is the session salt | Replacing it signs the administrator out everywhere |
| `last_used_at` records each use | A synced passkey's signature counter stays at zero |
| A challenge is answered once, within 5 minutes | A copied sign-in request cannot sign in again (`PasskeyChallengeStore`) |

## Enrollment Links

An enrollment link signs an administrator in once, to register a passkey. It expires after 24 hours, after its first use, or when the administrator is reset.

| Source | When |
|---|---|
| Super admin creates an administrator | Mails a link after saving |
| Super admin resets sign-in | Deletes their passkeys, ends their sessions and agents, mails a new link |
| `rake 'admin:create[EMAIL]'` | Creates an administrator, mails a link and prints it |
| `rake 'admin:enroll[EMAIL]'` | Resets an administrator, mails a link and prints it |

The link goes only to the administrator's mailbox, through Amazon SES as `Settings.mail.from`. A failed delivery shows an alert and reaches Sentry, and a reset or the console sends another. Opening a link only shows a button, so a mail scanner's preview does not use it up.

## Passkey Check

A change to who can sign in asks for a passkey used within the last 5 minutes. A stolen session alone therefore cannot add a passkey, delete one, reset another administrator, or approve an agent ([mcp.md](mcp.md#agent-sign-in)).

1. Send the administrator to the passkey check on the default domain.
2. Verify one of their own passkeys there.
3. Return them to the page they came from, with a message asking them to repeat the change within that window.

Rack::Attack throttles sign-in, enrollment links and passkey checks to 20 attempts per IP per hour.

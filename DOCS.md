# Implementation decisions

## Cipher compatibility

Cipher payloads remain opaque encrypted JSON. Response construction merges server-managed fields into the decoded object and preserves client-owned fields that the server does not understand. This lets newer clients store fields such as passkey credentials without the server stripping them.

## Cryptographic formats

- Vault keys use Bitwarden CipherString type 2, AES-256-CBC with PKCS#7 padding and HMAC-SHA256. The key schedule is expanded once per payload, and the final padded block is assembled on the stack to avoid an extra plaintext allocation.
- Client master-key derivation and password verification follow Bitwarden's PBKDF2-HMAC-SHA256 formats. Password comparison uses a constant-time byte comparison.
- The user symmetric key is generated as 64 random bytes. HKDF-SHA256 uses the protocol labels `enc` and `mac` to derive its encryption and authentication keys.
- RSA-2048 key generation shells out to OpenSSL during account creation. The PKCS#8 private key is wrapped with the user's symmetric key.
- TOTP follows RFC 6238 with a six-digit code and a one-step clock-drift window. Successful verification returns the matched step so callers can reject replays.
- JWTs use HS256 and retain the payload as JSON text.

## TLS and local trust

The server creates a local P-256 CA and localhost certificate in Blood. Certificate validity starts one hour before creation to tolerate clock skew. On Linux, `certutil` installs the CA in Chrome or Chromium NSS profiles without requiring sudo.

## Database portability

The database layer keeps SQLite and PostgreSQL behind one connection and query interface. Query parameters use `?` in application SQL and are rewritten to PostgreSQL's numbered `$n` form. Query results are normalized to optional strings so the storage backends share row decoding code.

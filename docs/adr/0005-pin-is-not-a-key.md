# ADR 0005: PIN is not a key

- **Date:** 2026-09-15
- **Status:** Superseded (2026-10-16, 2026-12-22)
- **Source:** docs/ARCHITECTURE.md §8.2, §19 (M1)

## Context

A 6-digit PIN carries ~20 bits of entropy. If the PIN (even Argon2id-stretched) alone protects the vault, an attacker with the extracted DB and blobs runs the full keyspace in under a minute — 10^6 candidates is simply not a large number. That failure is unrecoverable: you cannot re-key data that is already exfiltrated.

## Decision

The PIN is never a key, and never the only factor. Its Argon2id output (m=64 MiB, t=3, p=2) is used only as the HKDF salt. The actual key material comes from a non-exportable, hardware-backed, TEE-rate-limited Android Keystore key (`setUserAuthenticationRequired(true)`, StrongBox where available). Both factors are required and neither is sufficient: an attacker with the database gets nothing without the device's secure element; an attacker with the device gets nothing without the PIN.

## Consequences

- Offline PIN cracking against extracted data is infeasible.
- Devices with no secure lock screen cannot use auth-bound keys; the app refuses to create a vault until a device lock is set — no software-only fallback.
- Biometric re-enrolment invalidates the Keystore key (`setInvalidatedByBiometricEnrollment(true)`), which is correct security-wise; the mandatory recovery passphrase (A3) is what makes this survivable.

## Alternatives rejected

- **PIN-derived encryption key:** cracked in seconds on a laptop/GPU regardless of KDF iterations.
- **Software-only key fallback:** silently downgrades every user's security to "PIN-derived".
- **Keystore key alone (no PIN):** possession of the unlocked device is sufficient.

## Update (2026-10-16)

The app PIN described above was removed on 2026-10-12 (the phone's own
authentication opens the vault). On 2026-10-16, by product decision, a
6-digit **vault PIN** replaced the six recovery words as the *recovery*
secret. That PIN alone (Argon2id, 256 MiB, t = 4) protects the keyring in
Drive, which is the case this ADR warns about: an attacker with the Drive
data can search all 10⁶ PINs offline. The risk is recorded in
THREAT_MODEL §4; the on-device key is unaffected.

## Update (2026-12-22)

The vault PIN is gone too. dokki makes the recovery secret itself, 32
random bytes, and keeps it in the same Drive file as the keys it opens:
Google sign-in is all a restore asks for (ADR 0011). dokki has no PIN of
any kind any more. Only a backup made with one before this date still asks
for it, once.

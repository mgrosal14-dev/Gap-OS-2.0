# ADR-0006 — Security Boundaries and Honest Claims

- **Status:** Accepted
- **Date:** 2026-12-06
- **Phase:** 1
- **Deciders:** GAP OS architecture team

## Context

Operating-system security claims are easy to make and hard to prove. GAP OS must protect users without overstating what is implemented.

## Decision

GAP OS uses layered, existing Linux security mechanisms:

| Boundary | Mechanism |
| --- | --- |
| Users | Linux DAC, PAM, systemd-logind |
| Privilege | Polkit and narrow privileged helpers |
| Third-party apps | Flatpak/bubblewrap + portals |
| Native apps | AppArmor and systemd hardening where profiles exist |
| Devices | xdg-desktop-portal + GAP permission policy |
| Network | nftables/firewalld, default-deny inbound |
| Disk | LUKS2 |
| Boot | UEFI Secure Boot, signed shim/UKI, MOK |
| Updates | Signed APT/Flatpak metadata |
| Audit | Structured security events and permission history |

## Rules

1. A security feature is “implemented” only when it is built, integrated, tested, and documented.
2. Native apps are not described as sandboxed unless an enforced profile exists.
3. Secure Boot is not described as supported until a clean install boots with it enabled on test hardware.
4. Encryption protects data at rest; it does not protect a compromised running session.
5. Administrator compromise is a real limitation and must be documented.
6. No “security score,” “military-grade,” or “unhackable” language.
7. Permission prompts must name the app, the resource, and the consequence.
8. Permission decisions must be revocable.
9. Security events must be truthful and actionable, not alarmist.
10. Threat model and limitations are published with each release.

## Consequences

### Positive
- Defensible security posture.
- Clear user expectations.
- Easier audits and reviews.
- Avoids security theater.

### Negative
- Some features will ship later because they cannot be faked.
- The product must communicate limitations, which is less marketing-friendly.
- Native app sandboxing will be uneven until AppArmor profiles mature.

## Review

Review after Phase 7 and before every major release. Update the threat model whenever a new privileged service, portal, or update channel is added.

# Decisions

## Decision 1: Virtualization and lab network on Apple Silicon

**Date:** 2026-12-14

**Considered:**
- *Bridged network*: VMs join campus Wi-Fi; network blocks bridged clients and
  exposes Samba server to strangers.
- *Host-only network*: VMs see each other and host, but no Internet for apt and
  Windows updates without a second adapter.
- *UTM Shared Network*: private subnet with NAT to Internet and VM-to-VM traffic.

**Chose:** UTM 4 Shared Network `192.168.64.0/24`, gateway `192.168.64.1`.
Ubuntu server `srv-adilet01` at `192.168.64.2/24` (`enp0s1`); Windows
`WIN-LAW01` at `192.168.64.4/24`. Hosts entry on Windows: `192.168.64.2 srv-adilet01`.

**Why:** Works natively on MacBook M5 Pro (ARM64), isolates lab from campus
Wi-Fi, allows updates and SMB between nodes.

**Cost:** 0 KZT. About 30 minutes to check subnet, set hostnames, hosts file and UFW.

---

## Decision 2: Laptop data protection (client special requirement)

**Date:** 2026-12-14

**Considered:**
- *Windows password only*: lost laptop disk can be read by removing it or booting
  from external media; fails client requirement.
- *EFS per-file encryption*: protects only selected files; users forget new files
  and it is not whole-disk.
- *BitLocker + password policy + USB block*: whole-disk encryption, strong login
  policy, blocked removable storage.

**Chose:** BitLocker XTS-AES on `C:` with recovery key, password policy
(min 12, max age 60, lockout 5 attempts / 15 min), USB mass storage blocked
(`USBSTOR` Start=4, `RemovableStorageDevices\Deny_All=1`). Case files stay on
server share `S:`, not permanently on laptops.

**Why:** Lost laptop cannot be read without BitLocker credentials; infected client
USB sticks cannot mount. Lawyers still work offline in court on encrypted files.

**Cost:** 0 KZT software (Windows 11 Pro/Enterprise per hardware standard).
About 30 minutes per laptop to apply baseline and store recovery key.

**Gap handled:** BitLocker does not protect an unlocked laptop; we add screen lock
by idle timeout and tell lawyers to lock before leaving the laptop.

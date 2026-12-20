# Decisions

## Decision 1: Virtualization and lab network on Apple Silicon

**Date:** 2026-12-14

**Considered:**
- Bridged network: VMs join campus Wi-Fi; blocked and exposes Samba.
- Host-only: no Internet updates.
- UTM Shared Network: private subnet with NAT and VM-to-VM traffic.

**Chose:** UTM 4 Shared Network `192.168.64.0/24`, gateway `192.168.64.1`.
Ubuntu `srv-adilet01` at `192.168.64.2/24` (`enp0s1`); Windows `WIN-LAW01` at `192.168.64.4/24`.
Windows hosts entry: `192.168.64.2 srv-adilet01`.

**Why:** Works natively on MacBook M5 Pro (ARM64), isolates lab, allows updates and SMB.

**Cost:** 0 KZT; ~30 min setup.

## Decision 2: Laptop data protection (client special requirement)

**Date:** 2026-12-14

**Considered:**
- Windows password only: disk readable if removed; fails requirement.
- EFS per-file: forgetful, not whole-disk.
- BitLocker + password policy + USB block: whole-disk encryption, strong login policy, blocked removable storage.

**Chose:** BitLocker XTS-AES 256 on C: with recovery/startup password, password policy
(min 12, max age 60, lockout 5/15), USB mass storage blocked (`USBSTOR` Start=4,
`Deny_All=1`). Client files live on server share S:.

**Why:** Lost laptop cannot be read without BitLocker credentials; infected client USB sticks cannot mount.

**Cost:** 0 KZT software; ~30 min per laptop.

**Gap handled:** BitLocker does not protect an unlocked laptop; add screen lock timeout and user training.

## Decision 3: Security baseline implementation and lab fallback

**Date:** 2026-12-21

**Considered:**
- TPM-only BitLocker binding: in UTM ARM vTPM PCR binding failed with 0xc0310102.
- Password + recovery password protector: works reliably in UTM ARM, allows BitLocker to encrypt the disk (`Used Space Only Encrypted`, 100%, Protection On).

**Chose:** Allow BitLocker without compatible TPM (`AllowBitLockerWithoutCompatibleTPM=1`, GPO password policy enabled), startup password protector + recovery password protector; on real laptops with TPM 2.0 use TPM + recovery key in office safe.

**Cost:** 0 KZT. Gaps: offline backup uses dedicated admin USB HDD in safe while endpoint USB stays blocked.

## Decision 4: Onboarding and inventory automation

**Date:** 2026-12-21

**Considered:**
- Manual creation: slow/error-prone for 10 staff.
- PowerShell only: cannot manage Ubuntu/Samba natively.
- Bash on Ubuntu + PowerShell on Windows: native OS tools, idempotent, logged.

**Chose:** `scripts/bash/new-adilet-user.sh` on srv-adilet01, `scripts/powershell/New-AdiletUser.ps1` on WIN-LAW01, `Get-AdiletInventory.ps1` -> `C:\AdiletData\Inventory\inventory.csv` (copy in `evidence/inventory.csv`).

**Why:** Native tools on each OS; running twice changes nothing (tested twice on both VMs).

**Cost:** 0 KZT; ~2 hours scripts; ~1 min per employee.

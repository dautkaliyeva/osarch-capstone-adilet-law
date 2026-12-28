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

## Decision 5: Hardware procurement standard

**Date:** 2026-12-21

**Considered:**

*Mixed consumer laptops per person*: cheaper per unit, but different chargers, drivers, warranty terms and inconsistent BitLocker/TPM support.

*One standard model per role from Kazakh vendors*: higher initial clarity, same security baseline, local warranty and prices in KZT.

*Refurbished server vs new server*: new enterprise server costs significantly more; refurbished Dell T150 from Сервермолл includes 3-year on-site warranty and covers the 10-person firm's Samba share and backup.

**Chose:** One model per role: Lenovo ThinkPad X1 Carbon Gen 13 for the partner, HP ProBook 4 G2i 16 for lawyers (6 + 1 spare), Lenovo ThinkPad E14 Gen 7 for assistants, HP Pro Mini 260 G9 for the office manager, refurbished Dell PowerEdge T150 4LFF for the server, Ippon Back Basic 1500 UPS and Seagate Expansion 2 TB offline HDD.

**Why:** uniform Windows 11 Pro + TPM 2.0 baseline, one set of chargers/drivers, fast spare replacement for lost lawyer laptops; prices verified in KZT on 2026-12-21 with screenshots in [evidence/vendor-quotes/](../evidence/vendor-quotes/).

**Cost:** Total 10 414 895 KZT for 10 staff.

## Decision 6: Client gaps — no USB sticks vs offline backup, and unlocked laptop

**Date:** 2026-12-21

**Considered:**

*Block all USB devices including admin drives*: would make offline backup impossible.

*Block endpoint USB mass storage, allow dedicated admin USB HDD only on server*: protects endpoints from infected client sticks while keeping weekly offline backup in the safe.

*BitLocker only*: does not protect a laptop that is stolen while unlocked; add screen-lock timeout and user rule to lock before leaving.

**Chose:** Endpoint USB mass storage blocked (`USBSTOR Start=4`, `RemovableStorageDevices\Deny_All=1`); dedicated Seagate Expansion 2 TB HDD used only by server administrator for weekly offline copy in office safe. Screen-lock timeout and staff training added.

**Why:** meets the client's request about infected USB sticks and lost laptops without losing ransomware/fire protection for the server data.

**Cost:** 76 990 KZT for offline HDD; 1 hour staff training.

---

## Decision 7: Nightly backup and lab disk limitation

**Date:** 2026-12-28

**Considered:**
- *Manual backup*: relies on staff remembering; easy to forget before court deadlines.
- *Nightly systemd timer + tar.gz rotation*: runs by itself at 02:30, logs every run, keeps newest 7 archives, checks free space and archive integrity.
- *Backup on separate disk*: planned for real server (Dell PowerEdge T150 with 2x2 TB RAID 1 + separate backup disk and 2 TB offline USB HDD in safe).

**Chose:** `scripts/bash/backup-share.sh` run by `adilet-backup.timer` every night at 02:30 (`Persistent=true`), archive `/srv/share` to `/srv/backup/share-YYYY-MM-DD_HHMM.tar.gz`, test archive with `tar --list`, rotate keeping newest 7 archives, log to `/var/log/adilet-backup.log`.

**Lab limitation:** in UTM Ubuntu VM no second virtual disk was attached (`lsblk` shows only `vda` with LVM `/`), so in the lab `/srv/backup` is a directory on the system disk with mode 700. Real office server uses a separate backup disk according to `docs/hardware-standard.md`.

**Why:** covers deleted files and failed share disk, gives auditable log and tested restore (`/tmp/restore`), zero software cost.

**Cost:** 0 KZT software; ~45 min setup/tests; real office adds offline HDD 76 990 KZT (already in hardware standard).

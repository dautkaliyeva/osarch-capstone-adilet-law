# Adilet Law Partners — standard IT environment (team adilet-law)

IFT 103 Operating System Architecture — Capstone, Variant 7 (Adilet Law Partners).
Team **adilet-law**: Dautkaliyeva Diana, Kabdulda Aiym (2 members).

## Client and request

Adilet Law Partners is a 10-person law firm in Almaty: 6 lawyers, 2 assistants,
1 office manager, 1 partner. Laptops travel to court, and one laptop with client
files was lost last year. The client asked:

> "If a laptop is lost, nobody must be able to read it. And no USB sticks — clients
> bring infected ones."

Special requirement: disk encryption on the Windows node, password policy, USB
storage blocked, and a runbook for a lost laptop.

## Lab nodes

| Node | OS | Role | Address |
|------|----|------|---------|
| `srv-adilet01` | Ubuntu Server 24.04 LTS (ARM64) | Samba share, SSH, UFW, backup | `192.168.64.2/24` (`enp0s1`) |
| `WIN-LAW01` | Windows 11 Pro (ARM64) | lawyer laptop: BitLocker, password policy, USB block | `192.168.64.4/24` |

Network: UTM Shared Network `192.168.64.0/24`, gateway `192.168.64.1`.
Host machine: MacBook M5 Pro (UTM 4). Why this network: [docs/decisions.md](docs/decisions.md).

## Repository structure

    README.md
    BUILD-LOG.md
    docs/architecture.md
    docs/decisions.md
    docs/hardware-standard.md
    scripts/bash/new-adilet-user.sh
    scripts/powershell/New-AdiletUser.ps1
    scripts/powershell/Get-AdiletInventory.ps1
    scripts/powershell/Set-AdiletSecurityPolicy.ps1
    evidence/deployment-walkthrough.md
    evidence/inventory.csv
    evidence/screenshots/
    evidence/vendor-quotes/

## Automation and why each shell

| Task | Script | Shell | Why this shell |
|------|--------|-------|----------------|
| Onboarding (Windows) | `New-AdiletUser.ps1` | PowerShell 5.1 | LocalAccounts cmdlets, NTFS ACL via icacls, `-WhatIf` |
| Inventory | `Get-AdiletInventory.ps1` | PowerShell 5.1 | `Get-CimInstance` returns typed WMI objects; `Export-Csv` appends cleanly |
| Security baseline | `Set-AdiletSecurityPolicy.ps1` | PowerShell 5.1 | `net accounts`, registry, `manage-bde` are native Windows administration tools |
| Onboarding (server) | `new-adilet-user.sh` | bash | `useradd`/`groupadd`/`install`/`usermod` are native on Ubuntu; no extra runtime |

All scripts are idempotent (safe to run twice) and log to:
- `C:\AdiletData\Logs\onboarding.log`
- `C:\AdiletData\Logs\security-policy.log`
- `/var/log/adilet-onboarding.log`

## Special requirement — implemented and visible

- **BitLocker**: `manage-bde -status C:` shows `Used Space Only Encrypted`, `100.0%`, `XTS-AES 256`, `Protection On`, key protector `Password`. In UTM ARM vTPM PCR binding returned `0xc0310102`, so the lab uses a startup password protector; real laptops with TPM 2.0 use TPM + recovery password in office safe.
- **Password policy**: min 12 chars, max age 60 days, lockout 5 attempts / 15 min.
- **USB storage blocked**: `USBSTOR\Start = 0x4` and `RemovableStorageDevices\Deny_All = 0x1`.
- **Gaps handled**: offline backup uses a dedicated admin USB HDD in the safe while endpoint USB stays blocked; BitLocker does not protect an unlocked laptop, so screen lock + user training are added.

## Team roles

- **Dautkaliyeva Diana** — Linux server (`srv-adilet01`), Samba, UFW, onboarding/inventory/security scripts, BitLocker/USB evidence, architecture, decisions.
- **Kabdulda Aiym** — hardware standard research (Kazakh vendors, KZT prices, dates), vendor screenshots, review of decisions/README, BUILD-LOG updates.

## AI-use declaration

AI assistants were used as a supporting tool for wording and command lookup. All commands were executed and verified in the lab; screenshots, logs and CSV are from our VMs.

## Known limits

- Team has 2 members; both have commits in GitHub.
- One Windows VM plays a lawyer laptop; spare is simulated by snapshot (Milestone 3).
- Lab BitLocker uses password protector fallback because vTPM PCR binding fails in UTM ARM; real laptops use TPM 2.0 + recovery key in safe.
- No domain controller: local Windows accounts and Samba accounts via scripts.

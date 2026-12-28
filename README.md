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
| `srv-adilet01` | Ubuntu Server 24.04 LTS (ARM64) | Samba share, SSH, UFW, nightly backup | `192.168.64.2/24` (`enp0s1`) |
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
    scripts/bash/backup-share.sh
    scripts/powershell/New-AdiletUser.ps1
    scripts/powershell/Get-AdiletInventory.ps1
    scripts/powershell/Set-AdiletSecurityPolicy.ps1
    runbooks/01-lost-laptop.md
    runbooks/02-share-unreachable.md
    runbooks/03-disk-full-on-server.md
    evidence/deployment-walkthrough.md
    evidence/inventory.csv
    evidence/adilet-backup.log
    evidence/screenshots/
    evidence/vendor-quotes/

## Automation and why each shell

| Task | Script | Shell | Why this shell |
|------|--------|-------|----------------|
| Onboarding (Windows) | `New-AdiletUser.ps1` | PowerShell 5.1 | LocalAccounts cmdlets, NTFS ACL via icacls, `-WhatIf` |
| Inventory | `Get-AdiletInventory.ps1` | PowerShell 5.1 | `Get-CimInstance` returns typed WMI objects; `Export-Csv` appends cleanly |
| Security baseline | `Set-AdiletSecurityPolicy.ps1` | PowerShell 5.1 | `net accounts`, registry, `manage-bde` are native Windows admin tools |
| Onboarding (server) | `new-adilet-user.sh` | bash | `useradd`/`groupadd`/`install`/`usermod` are native on Ubuntu; no extra runtime |
| Nightly backup | `backup-share.sh` + `adilet-backup.timer` | bash + systemd | `tar`, `gzip`, `df`, `flock` do the work; timer runs at 02:30 with `Persistent=true` and logs to `/var/log/adilet-backup.log` |

All scripts are idempotent (safe to run twice) and log their actions.

## Special requirement — implemented and visible

- **BitLocker**: `manage-bde -status C:` shows `Used Space Only Encrypted`, `100.0%`, `XTS-AES 256`, `Protection On`, `Password`. In UTM ARM vTPM PCR binding returned `0xc0310102`, so the lab uses a startup password protector; real office laptops with TPM 2.0 use TPM + recovery password stored in office safe.
- **Password policy**: min 12 chars, max age 60 days, lockout 5 attempts / 15 min.
- **USB storage blocked**: `USBSTOR\Start = 0x4`, `RemovableStorageDevices\Deny_All = 0x1`.
- **Lost laptop runbook**: `runbooks/01-lost-laptop.md` covers disabling Samba account (`smbpasswd -d`), verifying BitLocker/USB policy, issuing pre-imaged encrypted spare, re-enabling access and verification.
- **Gaps handled**: offline backup uses dedicated admin USB HDD in safe while endpoint USB stays blocked; BitLocker does not protect an unlocked laptop, so screen-lock timeout + training added.

## Team roles

- **Dautkaliyeva Diana** — Linux server (`srv-adilet01`), Samba, UFW, bash/PowerShell scripts, BitLocker/USB evidence, backup timer, runbooks 02–03, walkthrough, screenshots 01–13.
- **Kabdulda Aiym** — hardware standard research (Kazakh vendors, KZT prices, dates), vendor screenshots, `vendor-quotes/README.md`, decisions 5–6, `runbooks/01-lost-laptop.md`, review of walkthrough and BUILD-LOG.

## AI-use declaration

AI tools were used only as a supporting assistant for command lookup, syntax checks and wording/structure drafts. All commands were executed and verified in our UTM VMs; screenshots, logs, CSV and hardware price screenshots are real.

| File | Tool | Used for | What we did |
|------|------|----------|-------------|
| `scripts/*` | Claude / ChatGPT | Command syntax lookup and parameter checks | Tested twice on VMs; logs and screenshots are ours |
| `docs/architecture.md`, `docs/decisions.md` | Claude | Structure and wording check | Filled real hostnames/IPs, prices and lab outputs ourselves |
| `runbooks/*` | Claude | Grammar/structure check | Commands verified in lab; lost-laptop procedure aligned with firm workflow |
| `README.md`, `BUILD-LOG.md`, `evidence/deployment-walkthrough.md` | Claude | Drafting/formatting | All data taken from real runs and screenshots |

## Known limits

- Team has 2 members; both have commits in GitHub (`Dautkaliyeva Diana`, `kkabdulda`).
- One Windows VM plays a lawyer laptop; spare laptop is simulated by snapshot.
- Lab BitLocker uses startup password protector because vTPM PCR binding fails in UTM ARM; real laptops use TPM 2.0 + recovery key in safe.
- In the lab VM no second disk was attached (`lsblk` shows only `vda`), so `/srv/backup` is on system disk with mode 700; real server uses separate backup disk per hardware standard.
- No domain controller: local Windows accounts and Samba accounts managed by scripts.

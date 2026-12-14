# Adilet Law Partners — standard IT environment (team adilet-law)

IFT 103 Operating System Architecture — Capstone, Variant 7 (Adilet Law Partners).
Team **adilet-law**: Dautkaliyeva Diana, Kabdulda Aiym (2 members).

## Client and request

Adilet Law Partners is a 10-person law firm in Almaty: 6 lawyers, 2 assistants,
1 office manager, 1 partner. Laptops travel to court, and one laptop with client
files was lost last year. The client asked:

> "If a laptop is lost, nobody must be able to read it. And no USB sticks — clients
> bring infected ones."

Special requirement: disk encryption on the Windows node, a password policy, USB
storage blocked, and a runbook for a lost laptop.

## Lab nodes

| Node | OS | Role | Address |
|------|----|------|---------|
| `srv-adilet01` | Ubuntu Server 24.04 LTS (ARM64) | Samba share, SSH, UFW, future backup | `192.168.64.2/24` (`enp0s1`) |
| `WIN-LAW01` | Windows 11 (ARM64) | lawyer laptop: BitLocker, password policy, USB block | `192.168.64.4/24` |

Network: UTM Shared Network `192.168.64.0/24`, gateway `192.168.64.1`.
Host machine: MacBook M5 Pro (UTM 4). Why this network:
[docs/decisions.md](docs/decisions.md).

## Repository structure

~~~text
README.md
BUILD-LOG.md
docs/architecture.md
docs/decisions.md
docs/hardware-standard.md
scripts/bash/
scripts/powershell/
runbooks/
evidence/deployment-walkthrough.md
evidence/screenshots/
~~~

## Team roles

- **Dautkaliyeva Diana** — Linux server (`srv-adilet01`), Samba, UFW, bash scripts, runbooks.
- **Kabdulda Aiym** — Windows node (`WIN-LAW01`), PowerShell scripts, security baseline, hardware standard.

## AI-use declaration

| File | Tool | Used for | What we did |
|------|------|----------|-------------|
| `README.md`, `docs/architecture.md`, `docs/decisions.md` | Claude | Wording and markdown structure check | Entered real hostnames/IPs ourselves, verified in UTM |
| Lab commands | none | Run directly in UTM VMs | Confirmed with screenshots in `evidence/screenshots/` |
| `BUILD-LOG.md`, `README.md` | ChatGPT (Codex) | Explained the architecture and decisions and helped update the Milestone 1 build log and this declaration | Aiym reviewed both documents and confirmed the update |

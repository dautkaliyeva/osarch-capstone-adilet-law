# Architecture

## Lab diagram

MacBook M5 Pro — UTM 4 Shared Network 192.168.64.0/24
Gateway: 192.168.64.1

WIN-LAW01 (Windows 11 Pro ARM64, 192.168.64.4/24)  <--- SMB 445 / SSH 22 / ping --->  srv-adilet01 (Ubuntu Server 24.04 ARM64, 192.168.64.2/24 enp0s1)

## Addresses and services

| Address | Node | Services | Access rule |
|---------|------|----------|-------------|
| 192.168.64.1 | UTM gateway | NAT to Internet | VMs |
| 192.168.64.2 | `srv-adilet01` | SSH 22, SMB 445 | UFW allows `192.168.64.0/24` only |
| 192.168.64.4 | `WIN-LAW01` | ICMPv4 echo allowed | `192.168.64.0/24` |

## Share layout on srv-adilet01

- `/srv/share` — root:adilet-staff, mode 0750.
- `/srv/share/lawyers`, `/srv/share/assistants`, `/srv/share/management` — 2770.
- `/srv/share/users/<name>` — 0700.
- Samba `[share]` points to `/srv/share`, `valid users = @adilet-staff`.

## Security baseline on WIN-LAW01 (Variant 7)

- BitLocker XTS-AES 256 on C: (`Used Space Only Encrypted`, 100%, Protection On, Password protector).
- Password policy: min 12, max age 60 days, lockout 5 attempts / 15 min.
- USB mass storage blocked (`USBSTOR` Start=4, `RemovableStorageDevices\Deny_All=1`).

## Reasoning

- Shared Network isolates lab from campus Wi-Fi and provides NAT for updates.
- Client files live on server share S: (`\\srv-adilet01\share`), not permanently on laptops.
- Lost laptop: disk encrypted, USB blocked, Samba account can be disabled (runbook M3).

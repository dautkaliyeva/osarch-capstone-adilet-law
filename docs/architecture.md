# Architecture

## Lab diagram

~~~text
MacBook M5 Pro — UTM 4 Shared Network 192.168.64.0/24
Gateway: 192.168.64.1

+---------------------------+       SMB tcp/445        +---------------------------+
| WIN-LAW01                 |------------------------->| srv-adilet01              |
| Windows 11 ARM64          |<-------------------------| Ubuntu Server 24.04 ARM64 |
| 192.168.64.4/24           |   ICMP ping / SSH 22     | 192.168.64.2/24 (enp0s1)  |
| BitLocker, password policy|                          | Samba (smbd on 445),      |
| USB storage blocked       |                          | SSH (22), UFW active      |
+---------------------------+                          +---------------------------+
~~~

## Addresses and services

| Address | Node | Services | Access rule |
|---------|------|----------|-------------|
| 192.168.64.1 | UTM gateway | NAT to Internet | VMs |
| 192.168.64.2 | `srv-adilet01` | SSH 22, SMB 445 | UFW allows `192.168.64.0/24` only |
| 192.168.64.4 | `WIN-LAW01` | ICMPv4 echo allowed for lab check | `192.168.64.0/24` |

Both nodes reach each other:
- Windows `hosts` file has `192.168.64.2 srv-adilet01`.
- Windows Firewall has inbound ICMPv4 echo allowed.
- UFW on `srv-adilet01` allows `22/tcp` and `Samba` from `192.168.64.0/24`.

## Share and security plan

- Samba share `[share]` at `/srv/share`, `valid users = @adilet-staff`.
- Windows security baseline for Variant 7: BitLocker on `C:`, password policy
  (min 12, max age 60, lockout 5), USB mass storage blocked
  (`USBSTOR` Start=4, `RemovableStorageDevices\Deny_All=1`).
- Client case files will live on `S:` (`\\srv-adilet01\share`), not permanently
  on laptops.

## Reasoning

- UTM Shared Network gives VM-to-VM traffic and NAT for updates without exposing
  Samba to campus Wi-Fi.
- Server address `192.168.64.2` is fixed in the lab plan; Windows is `192.168.64.4`.
- Lost laptop scenario: disk is encrypted, USB storage is blocked, and the Samba
  account can be disabled (runbook in Milestone 3).

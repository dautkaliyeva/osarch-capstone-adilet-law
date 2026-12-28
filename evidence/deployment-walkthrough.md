# Deployment walkthrough — from empty Mac/UTM to working lab

Verified on MacBook M5 Pro with UTM 4 (Shared Network 192.168.64.0/24) and screenshots in `evidence/screenshots/`.

## 1. Network and VMs

1. Create two UTM VMs on Shared Network:
   - `srv-adilet01`: Ubuntu Server 24.04 LTS ARM64, user `dautkaliyeva`;
   - `WIN-LAW01`: Windows 11 Pro ARM64.
   Check: both VMs receive `192.168.64.0/24` addresses, gateway `192.168.64.1`.

## 2. Ubuntu server `srv-adilet01`

2. Set hostname and check IP:
   `sudo hostnamectl set-hostname srv-adilet01`
   `ip -4 addr show enp0s1`
   Expected: `192.168.64.2/24` on `enp0s1`. (screenshot 01)

3. Install SSH, Samba, create share and UFW rules:
   `sudo apt update && sudo apt install -y openssh-server samba`
   `sudo groupadd -f adilet-staff`
   `sudo install -d -o root -g adilet-staff -m 0750 /srv/share`
   Add `[share]` section (`path = /srv/share`, `valid users = @adilet-staff`, `read only = no`).
   `testparm -s && sudo systemctl restart smbd`
   `sudo ufw allow from 192.168.64.0/24 to any port 22 proto tcp`
   `sudo ufw allow from 192.168.64.0/24 to any app Samba`
   `sudo ufw --force enable`
   Check: `sudo ss -tlnp | grep 445` shows `smbd`; `sudo ufw status` is active with 22/tcp and Samba allowed from 192.168.64.0/24. (screenshot 01)

## 3. Windows node `WIN-LAW01`

4. Rename PC, set hosts entry, allow ICMPv4:
   `Rename-Computer -NewName WIN-LAW01 -Restart`
   `Add-Content C:\Windows\System32\drivers\etc\hosts "192.168.64.2 srv-adilet01"`
   `New-NetFirewallRule -DisplayName "Allow ICMPv4-In" -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow`
   Check: `hostname` -> `WIN-LAW01`; `ping srv-adilet01` -> replies from 192.168.64.2, 0% loss; `Test-NetConnection srv-adilet01 -Port 445` -> `TcpTestSucceeded : True`. (screenshot 02)

5. Reverse ping from Ubuntu:
   `ping -c 3 192.168.64.4`
   Check: 3 packets transmitted, 3 received, 0% packet loss. (screenshot 03)

## 4. Security baseline on WIN-LAW01 (Variant 7)

6. Copy and run `Set-AdiletSecurityPolicy.ps1` (or apply commands manually):
   - password policy: `net accounts /minpwlen:12 /maxpwage:60 /lockoutthreshold:5 /lockoutduration:15 /lockoutwindow:15`
   - USB block: `USBSTOR\Start = 4`, `RemovableStorageDevices\Deny_All = 1`
   - BitLocker: in UTM ARM TPM PCR binding returned `0xc0310102`; enabled BitLocker with startup password protector and `manage-bde -on C: -EncryptionMethod xts_aes256 -UsedSpaceOnly`.
   Check: `manage-bde -status C:` shows `Used Space Only Encrypted`, `100.0%`, `XTS-AES 256`, `Protection On`, `Password`; `net accounts` shows 12/60/5/15; registry queries show `0x4` and `0x1`. (screenshot 04)

## 5. Onboarding automation

7. Ubuntu onboarding (`new-adilet-user.sh`):
   Copy script, `chmod +x ~/new-adilet-user.sh`.
   `sudo ~/new-adilet-user.sh aigerims lawyers`
   `sudo smbpasswd -a aigerims`
   `sudo ~/new-adilet-user.sh aigerims lawyers` (second run)
   `sudo tail -n 15 /var/log/adilet-onboarding.log`
   Check: first run creates user/group/folders; second run reports `exists` / `already in`; log contains both runs. (screenshot 05)

8. Windows onboarding (`New-AdiletUser.ps1`):
   `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`
   `cd C:\AdiletData\Scripts`
   `.\New-AdiletUser.ps1 -Name "Aigerim Sarsenova" -Department Lawyers -WhatIf`
   `.\New-AdiletUser.ps1 -Name "Aigerim Sarsenova" -Department Lawyers` (first real run, password `AdiletLaw2026!`)
   `.\New-AdiletUser.ps1 -Name "Aigerim Sarsenova" -Department Lawyers` (second run)
   Check: `-WhatIf` shows `What if:` lines and creates nothing; second run reports `already exists` / `already in`. (screenshots 06, 07)

## 6. Inventory

9. Run `Get-AdiletInventory.ps1`:
   `.\Get-AdiletInventory.ps1`
   `Get-Content C:\AdiletData\Inventory\inventory.csv`
   Check: table and CSV contain `WIN-LAW01`, `QEMU Virtual Machine`, `RAM_GB = 4`, `C_Free_GB = 34.2`, `OSBuild = 26300`; copied to `evidence/inventory.csv`. (screenshot 08)

## 7. Scheduled backup

10. Install `backup-share.sh` and systemd timer:
    `sudo install -m 0755 ~/backup-share.sh /usr/local/sbin/backup-share.sh`
    Create `/etc/systemd/system/adilet-backup.service` and `adilet-backup.timer` (OnCalendar=*-*-* 02:30:00, Persistent=true).
    `sudo systemctl daemon-reload && sudo systemctl enable --now adilet-backup.timer && sudo systemctl start adilet-backup.service`
    Check: `systemctl list-timers adilet-backup.timer` shows NEXT 02:30; log shows `archive ok: share-2026-12-28_1648.tar.gz (4,0K)` and `done: 1 archives kept`; second run keeps 2 archives. (screenshots 09, 12; log in `evidence/adilet-backup.log`)

11. Restore test:
    `sudo rm -rf /tmp/restore && sudo mkdir -p /tmp/restore`
    `sudo tar -xzf /srv/backup/share-2026-12-28_1648.tar.gz -C /tmp/restore`
    `sudo find /tmp/restore -maxdepth 4`
    Check: `/tmp/restore/share/lawyers/case-001.txt` and `/tmp/restore/share/users/aigerims` exist. (screenshot 10)

## 8. Runbook tests

12. Runbook 02 (share unreachable):
    `sudo systemctl stop smbd` -> `inactive`; `sudo systemctl start smbd` -> `active`. (screenshot 11)

13. Runbook 03 (disk/backup check):
    `df -h / /srv/backup` -> 55% used; `sudo systemctl start adilet-backup.service`; `tail -3 /var/log/adilet-backup.log` -> archive ok, 2 archives kept. (screenshot 12)

14. Runbook 01 (lost laptop):
    `sudo smbpasswd -d aigerims` -> Disabled, `Account Flags: [DU ]`;
    `sudo smbpasswd -e aigerims` -> Enabled, `Account Flags: [U ]`. (screenshot 13)

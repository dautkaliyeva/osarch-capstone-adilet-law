# Deployment walkthrough — Milestones 1–2 progress

Full walkthrough will be completed in Milestone 3.

1. **UTM Shared Network** — both VMs on `192.168.64.0/24`, gateway `192.168.64.1`.
   Check: Ubuntu `enp0s1` = `192.168.64.2/24`, Windows = `192.168.64.4/24`.
2. **Ubuntu server** — hostname `srv-adilet01`, `ssh` and `smbd` active, UFW active
   with 22/tcp and Samba allowed from `192.168.64.0/24`. Check: `01-ubuntu-ip-samba.png`.
3. **Windows node** — hostname `WIN-LAW01`, hosts entry `192.168.64.2 srv-adilet01`,
   inbound ICMPv4 echo rule. Check: `02-windows-ping-srv.png` (`TcpTestSucceeded : True`).
4. **Reverse ping** — Ubuntu pings `192.168.64.4`. Check: `03-ubuntu-ping-win.png`.
5. **Security baseline** — password policy 12/60/5/15, USBSTOR Start=4, Deny_All=1,
   BitLocker XTS-AES 256 Used Space Only Encrypted 100.0% Protection On (Password protector).
   Check: `04-windows-security.png`.
6. **Onboarding on server** — `new-adilet-user.sh` run twice for `aigerims lawyers`,
   set Samba password with `smbpasswd -a`. Check: `05-bash-onboarding-twice.png`.
7. **Onboarding on Windows** — `New-AdiletUser.ps1 -WhatIf`, real run, second run for `Aigerim Sarsenova` -> `aigerims`.
   Check: `06-ps-whatif.png`, `07-ps-second-run.png`.
8. **Inventory** — `Get-AdiletInventory.ps1`, `inventory.csv` (`WIN-LAW01`, QEMU Virtual Machine, 4 GB RAM, C: 63 GB / 34.2 GB free, Win 11 Pro build 26300).
   Check: `08-inventory-csv.png`, `evidence/inventory.csv`.

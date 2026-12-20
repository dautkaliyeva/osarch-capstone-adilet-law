# Screenshots

| File | Shows |
|------|-------|
| `01-ubuntu-ip-samba.png` | `srv-adilet01`, `192.168.64.2/24`, `smbd` on 445, UFW active |
| `02-windows-ping-srv.png` | `WIN-LAW01`, ping `srv-adilet01` 0% loss, `TcpTestSucceeded : True` on 445 |
| `03-ubuntu-ping-win.png` | `srv-adilet01`, ping `192.168.64.4`, 0% packet loss |
| `04-windows-security.png` | `WIN-LAW01`, BitLocker XTS-AES 256 100% Protection On, `net accounts`, USBSTOR=0x4, Deny_All=0x1 |
| `05-bash-onboarding-twice.png` | Two runs of `new-adilet-user.sh` for `aigerims lawyers` + `/var/log/adilet-onboarding.log` |
| `06-ps-whatif.png` | `New-AdiletUser.ps1 -Name "Aigerim Sarsenova" -Department Lawyers -WhatIf` |
| `07-ps-second-run.png` | Second run of `New-AdiletUser.ps1`: user/group/folder already exist |
| `08-inventory-csv.png` | `Get-AdiletInventory.ps1` table and `inventory.csv` for `WIN-LAW01` |
| `vendor-quotes/` | Kazakh hardware listing screenshots (model, price KZT, vendor, date) |

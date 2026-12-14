# Screenshots — Milestone 1

| File | Shows |
|------|-------|
| `01-ubuntu-ip-samba.png` | `srv-adilet01`: hostname, `enp0s1` `192.168.64.2/24`, `smbd` on 445, UFW `active` with 22/tcp and Samba allowed from `192.168.64.0/24` |
| `02-windows-ping-srv.png` | `WIN-LAW01`: `ping srv-adilet01` (0% loss, replies from `192.168.64.2`), `Test-NetConnection srv-adilet01 -Port 445` = `True`, source `192.168.64.4` |
| `03-ubuntu-ping-win.png` | `srv-adilet01`: `ping -c 3 192.168.64.4` — 3 received, 0% packet loss |

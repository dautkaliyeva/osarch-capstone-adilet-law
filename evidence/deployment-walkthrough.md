# Deployment walkthrough — Milestone 1 progress

Full walkthrough will be completed in Milestone 3. Verified steps:

1. **UTM Shared Network** — both VMs on `192.168.64.0/24`, gateway `192.168.64.1`.
   Check: Ubuntu `enp0s1` has `192.168.64.2/24`, Windows has `192.168.64.4/24`.
2. **Ubuntu server** — hostname `srv-adilet01`, `ssh` and `smbd` active, UFW active
   with rules for 22/tcp and Samba from `192.168.64.0/24`.
   Check: `01-ubuntu-ip-samba.png`.
3. **Windows node** — hostname `WIN-LAW01`, hosts entry `192.168.64.2 srv-adilet01`,
   inbound ICMPv4 echo rule.
   Check: `02-windows-ping-srv.png` (`TcpTestSucceeded : True` on 445).
4. **Reverse ping** — Ubuntu pings `192.168.64.4`.
   Check: `03-ubuntu-ping-win.png` (0% packet loss).

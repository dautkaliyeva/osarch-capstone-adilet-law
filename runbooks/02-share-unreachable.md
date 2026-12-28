# Runbook 02: File share is unreachable

## Symptom
- Drive S: shows a red X, or Windows says "Windows cannot access \\srv-adilet01\share".
- Lawyers cannot open or save client files on the server share.

## Who notices
Lawyers or assistants before a court deadline. If one person has the problem, check their PC/password; if everyone has it, check the server.

## Check
1. Can Windows resolve and ping the server?
   ping srv-adilet01
   ping 192.168.64.2
   Expected: 4 replies, 0% loss. If only name fails: check hosts entry 192.168.64.2 srv-adilet01.
2. Is SMB port 445 open?
   Test-NetConnection srv-adilet01 -Port 445
   Expected: TcpTestSucceeded : True.
3. Is Samba active on the server?
   systemctl is-active smbd
   Expected: active.
4. Is smbd listening on 445?
   sudo ss -tlnp | grep 445
   Expected: LISTEN line with smbd.
5. Does UFW allow Samba from the lab subnet?
   sudo ufw status | grep -i Samba
   Expected: ALLOW from 192.168.64.0/24.
6. Is smb.conf valid?
   testparm -s > /dev/null
   Expected: Loaded services file OK.
7. Is disk full on server?
   df -h / /srv/backup
   Expected: Use% below 90%. If full -> runbook 03.
8. Only one user affected?
   On server: sudo pdbedit -L | grep <username>
   On Windows: net use and cmdkey /list.

## Fix
- Name resolution fails: check hosts file on Windows.
- Address unreachable: verify UTM VM is running on Shared Network 192.168.64.0/24 and srv-adilet01 has 192.168.64.2/24 on enp0s1.
- smbd stopped: sudo systemctl restart smbd; check journalctl -u smbd -n 30.
- UFW blocks: sudo ufw allow from 192.168.64.0/24 to any app Samba.
- Bad config: restore /etc/samba/smb.conf.bak-adilet and restart smbd.
- Samba user disabled/missing: sudo smbpasswd -a <user> or sudo smbpasswd -e <user>; on Windows net use S: /delete and reconnect.

## Verify
1. On Windows: net use S: \\srv-adilet01\share /persistent:yes -> completed successfully.
2. dir S:\ lists folders; create and delete a test file.
3. Ask another user to open S:.

## Prevent
- Back up smb.conf before edits and run testparm -s.
- Create accounts only via new-adilet-user.sh.
- Check systemctl is-active smbd and df -h after power cuts.

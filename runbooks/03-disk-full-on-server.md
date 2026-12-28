# Runbook 03: Disk full on srv-adilet01

## Symptom
- Saving to S: fails with "There is not enough space on the disk".
- /var/log/adilet-backup.log shows space error.
- Samba behaves slowly or refuses writes.

## Who notices
Lawyers/assistants saving large PDF bundles, or admin checking backup log.

## Check
1. Which filesystem is full?
   df -h / /srv/backup
   Expected: Use% below 80%. Note which mount is high.
2. What is taking space?
   sudo du -xh --max-depth=2 /srv/share /var | sort -h | tail -10
   sudo journalctl --disk-usage
3. Check backups in /srv/backup:
   sudo ls -lh /srv/backup
   Expected: at most 7 share-*.tar.gz, no *.part leftovers.
4. Check inodes:
   df -i / /srv/backup

## Fix
- Old journal logs: sudo journalctl --vacuum-size=200M && sudo apt clean.
- Leftover partial backups: sudo find /srv/backup -maxdepth 1 -name '*.part' -delete.
- Too many old archives: remove oldest share-*.tar.gz after confirming list.
- Share files too big: do not delete client files without partner approval; move archived cases or add a bigger disk.
- Backup disk not mounted and root filled: sudo mount -a && findmnt /srv/backup.

## Verify
1. df -h / /srv/backup shows Use% below 80%.
2. sudo systemctl start adilet-backup.service && sudo tail -3 /var/log/adilet-backup.log -> done: ... archives kept.
3. Create and delete a test file on S: from Windows.

## Prevent
- Weekly check: df -h / /srv/backup and tail -3 /var/log/adilet-backup.log.
- Backup script keeps newest 7 archives and checks free space before running.

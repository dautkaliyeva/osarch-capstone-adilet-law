# Runbook 01: Lawyer laptop is lost or stolen (Variant 7)

## Symptom
- A lawyer reports their laptop (WIN-LAW01 or firm laptop) lost or stolen.
- Client case files could be on the laptop; client requires nobody can read the lost disk.
- Lost laptop must not access \\srv-adilet01\share.

## Who notices
The lawyer or partner immediately when laptop is missed; calls office manager / IT admin.

## Check
1. Confirm laptop name and user (e.g. aigerims).
2. On srv-adilet01 check Samba user:
   sudo pdbedit -L | grep <username>
3. Check BitLocker status on a firm laptop:
   manage-bde -status C:
   Expected: Protection On, XTS-AES 256, Used Space Only Encrypted or Fully Encrypted.
4. Confirm USB block:
   reg query "HKLM\SYSTEM\CurrentControlSet\Services\USBSTOR" /v Start -> 0x4
   reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" /v Deny_All -> 0x1

## Fix
1. Disable Samba account: sudo smbpasswd -d <username>.
2. Reset the user's Windows/firm passwords.
3. Give the lawyer the pre-imaged encrypted spare laptop (in lab verify WIN-LAW01 / snapshot).
4. Verify BitLocker Protection On and USB block 0x4 / 0x1.
5. Re-enable Samba access: sudo smbpasswd -e <username> or create new account.
6. Map S: \\srv-adilet01\share and test write.
7. Restore needed local files from /srv/backup if necessary.

## Verify
1. sudo pdbedit -L shows old account disabled/absent.
2. Spare laptop has BitLocker Protection On.
3. Spare laptop opens S: and writes test file.
4. Lost laptop cannot decrypt disk without startup password/recovery key in office safe.

## Prevent
- BitLocker XTS-AES 256 + recovery key in office safe.
- Password policy 12/60/5/15.
- USB blocked on endpoints; files live on S:.
- Screen lock timeout and rule to lock before leaving laptop.
- Pre-imaged encrypted spare laptop in office safe.
- Nightly backup + weekly offline copy in safe.

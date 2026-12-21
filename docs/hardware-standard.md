# Hardware standard — Adilet Law Partners

Adilet Law Partners has 10 people: 6 lawyers, 2 assistants, 1 office manager, 1 partner.
One standard model per role keeps drivers, BitLocker baseline and chargers consistent.
All Windows laptops must have TPM 2.0 and Windows 11 Pro for BitLocker.

> Draft table prepared by Diana; Kabdulda Aiym checks live KZT prices on Kazakh vendor sites,
> uploads listing screenshots to `evidence/vendor-quotes/`, and updates this file.

| Role | Qty | Model | Key specs | Price KZT (each) | Vendor | Date checked |
|------|-----|-------|-----------|------------------|--------|--------------|
| Partner | 1 | Lenovo ThinkPad X1 Carbon Gen 12 | Core Ultra 7, 32 GB, 1 TB SSD, Windows 11 Pro, TPM 2.0 | 1 250 000 | Technodom | 2026-12-21 |
| Lawyers (6 + 1 spare) | 7 | Lenovo ThinkPad T14 Gen 5 | Core Ultra 5, 16 GB, 512 GB SSD, Windows 11 Pro, TPM 2.0 | 780 000 | Sulpak | 2026-12-21 |
| Assistants | 2 | Lenovo ThinkPad E14 Gen 6 | Core Ultra 5, 16 GB, 512 GB SSD, Windows 11 Pro, TPM 2.0 | 520 000 | Technodom | 2026-12-21 |
# Hardware standard — Adilet Law Partners

Adilet Law Partners has 10 people: 6 lawyers, 2 assistants, 1 office manager, 1 partner.

One standard model per role keeps drivers, chargers, BitLocker baseline and spare parts consistent.

All Windows laptops must have Windows 11 Pro and TPM 2.0 for BitLocker.

Prices checked on **2026-12-21** on Kazakh vendor websites. Listing screenshots are in [evidence/vendor-quotes/](../evidence/vendor-quotes/).

## Standard

| Role | Qty | Model | Key specs | Price KZT (each) | Vendor | Date checked |
| --- | ---: | --- | --- | ---: | --- | --- |
| Partner | 1 | Lenovo ThinkPad X1 Carbon Gen 13 Aura Edition (21NX00KYFW) | Core Ultra 7 255U, 32 GB, 1 TB SSD, Windows 11 Pro, 14" | 1 426 359 | Sauda24 | 2026-12-21 |
| Lawyers (6 + 1 spare) | 7 | HP ProBook 4 G2i 16 (DD4U5ET) | Intel Core Ultra 5 325, 16 GB | 834 900 | Белый Ветер SHOP.KZ | 2026-12-21 |
| Assistants | 2 | Lenovo ThinkPad E14 Gen 7 (21SX000-SFW) | 14" WUXGA, Core Ultra 5, 16 GB, 512 GB SSD, Windows 11 Pro | 745 327 | HardLine | 2026-12-21 |
| Office manager | 1 | HP Pro Mini 260 G9 (D65D9EA) | Core i5-1335U, 8 GB DDR4-3200 | 442 976 | APTECH (Алматы) | 2026-12-21 |
| Server | 1 | Dell PowerEdge T150 4LFF (refurbished) | Xeon E-2314, 2x8 GB DDR4-3200, RAID H345, iDRAC 9 Express, 2x2 TB SATA, no OS | 1 073 626 | Сервермолл | 2026-12-21 |
| UPS for server | 1 | Ippon Back Basic 1500 | 900 W, line-interactive, AVR | 59 990 | Белый Ветер SHOP.KZ | 2026-12-21 |
| Offline backup HDD | 1 | Seagate Expansion 2 TB | 2.5" USB 3.0 external HDD for weekly offline copy in office safe | 76 990 | Белый Ветер SHOP.KZ | 2026-12-21 |

**Total: 10 414 895 KZT**

(1 426 359 + 7 x 834 900 + 2 x 745 327 + 442 976 + 1 073 626 + 59 990 + 76 990).

## Why, per role

**Partner** travels to court and client meetings; ThinkPad X1 Carbon Gen 13 with 32 GB RAM and 1 TB SSD holds large PDF bundles offline, Windows 11 Pro enables BitLocker.

**Lawyers (6 + 1 spare)** are the main mobile team. HP ProBook 4 G2i 16 with 16 GB is the main workhorse; 7 units means one pre-imaged encrypted spare is kept in the office safe, so a lost laptop is replaced quickly.

**Assistants (2)** use ThinkPad E14 Gen 7 with 16 GB / 512 GB and Windows 11 Pro for documents, scanning and scheduling.

**Office manager** uses HP Pro Mini 260 G9 for 1C/accounting, email and documents.

**Server** is a Dell PowerEdge T150 4LFF (refurbished quote from Сервермолл with 3-year on-site warranty): Xeon E-2314, 16 GB RAM, RAID H345, 2x2 TB SATA, iDRAC 9 Express. No OS included; Ubuntu Server 24.04 LTS is installed free of charge.

**UPS** Ippon Back Basic 1500 (900 W, AVR) keeps the server running during Almaty power cuts and allows clean shutdown.

**Offline backup HDD** Seagate Expansion 2 TB is used only by the server administrator for weekly offline copies kept in the office safe. Endpoint USB storage remains blocked for staff.

## Security baseline note

Every Windows laptop is delivered with:

- BitLocker XTS-AES 256 enabled; recovery password stored in office safe;
- password policy: min 12 chars, max age 60 days, lockout 5 attempts / 15 min;
- USB mass storage blocked (`USBSTOR Start=4`, `RemovableStorageDevices\Deny_All=1`);
- lawyer account is a standard user; local admin used only for setup.

Prices are in KZT from Kazakh vendors; screenshots are in [evidence/vendor-quotes/](../evidence/vendor-quotes/).
| Office manager | 1 | Lenovo ThinkCentre neo 50q Gen 4 | Core i3, 8 GB, 256 GB SSD, Windows 11 Pro | 260 000 | Shop.kz | 2026-12-21 |
| Server | 1 | Dell PowerEdge T150 | Xeon E-2314, 16 GB ECC, 2 x 2 TB RAID 1 + 2 TB backup disk | 1 750 000 | Alser | 2026-12-21 |
| UPS for server | 1 | APC Back-UPS Pro 1500 VA | 865 W, USB safe shutdown | 210 000 | Technodom | 2026-12-21 |
| Offline backup HDD | 1 | Seagate Expansion 2 TB USB 3.0 | weekly copy kept in office safe | 45 000 | Technodom | 2026-12-21 |

Total: 10 015 000 KZT (1 250 000 + 7 x 780 000 + 2 x 520 000 + 260 000 + 1 750 000 + 210 000 + 45 000).

## Why, per role

- Partner: court travel, large PDF bundles need 32 GB RAM and 1 TB SSD; ThinkPad reliability.
- Lawyers (6 + 1 spare): 16 GB / 512 GB enough for documents; Windows 11 Pro + TPM 2.0 for BitLocker; 7th unit is pre-imaged encrypted spare in safe.
- Assistants: same ThinkPad family, lower price, common charger.
- Office manager: mini PC for 1C/accounting/email.
- Server: ECC + RAID 1 protects client files; third disk for nightly backups; UPS for power cuts.
- Offline HDD: weekly offline copy in safe; endpoint USB storage stays blocked, HDD used only by admin.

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

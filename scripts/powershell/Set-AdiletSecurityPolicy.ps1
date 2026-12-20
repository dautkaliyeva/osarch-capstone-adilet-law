<#
.SYNOPSIS
    Applies the Adilet Law Partners security baseline on WIN-LAW01 (Variant 7).

.DESCRIPTION
    Applies:
    - password policy (min 12, max age 60, lockout 5 attempts / 15 min);
    - USB mass storage block (USBSTOR Start=4, RemovableStorageDevices\Deny_All=1);
    - BitLocker XTS-AES 256 on C: with password + recovery password protectors.

    Lab note: in UTM ARM vTPM PCR binding returned 0xc0310102, so BitLocker is
    configured with a startup password protector (real office laptops with
    TPM 2.0 use TPM + recovery password).
#>
#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [string]$LogFile = 'C:\AdiletData\Logs\security-policy.log',
    [string]$RecoveryFile = 'C:\AdiletData\Security\bitlocker-recovery.txt'
)

$ErrorActionPreference = 'Continue'

function Write-SecLog {
    param([string]$Message, [string]$Level = 'INFO')
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Write-Host $line
    Add-Content -Path $LogFile -Value $line
}

foreach ($dir in @((Split-Path $LogFile -Parent), (Split-Path $RecoveryFile -Parent))) {
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
}

Write-SecLog "Applying Adilet security baseline on $env:COMPUTERNAME"

# 1. Password policy
& net.exe accounts /minpwlen:12 /maxpwage:60 /lockoutthreshold:5 /lockoutduration:15 /lockoutwindow:15 | Out-Null
if ($LASTEXITCODE -ne 0) { Write-SecLog "net accounts failed ($LASTEXITCODE)" 'WARN' }
else { Write-SecLog "Password policy set: min 12 chars, max age 60 days, lockout 5/15 min" }

# 2. USB mass storage block
$usbPath  = 'HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR'
$denyPath = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices'
New-Item -Path $denyPath -Force | Out-Null
Set-ItemProperty -Path $usbPath  -Name Start -Type DWord -Value 4
Set-ItemProperty -Path $denyPath -Name Deny_All -Type DWord -Value 1
Write-SecLog "USB storage blocked: USBSTOR Start=4, RemovableStorageDevices Deny_All=1"

# 3. BitLocker policy keys (allow BitLocker without compatible TPM / password startup)
$fvePath = 'HKLM:\SOFTWARE\Policies\Microsoft\FVE'
New-Item -Path $fvePath -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\BitLocker' -Name AllowBitLockerWithoutCompatibleTPM -Type DWord -Value 1 -Force
Set-ItemProperty -Path $fvePath -Name UseAdvancedStartup -Type DWord -Value 1 -Force
Set-ItemProperty -Path $fvePath -Name EnableBDEWithNoTPM -Type DWord -Value 1 -Force
Write-SecLog "BitLocker policy keys set (AllowBitLockerWithoutCompatibleTPM=1, EnableBDEWithNoTPM=1)"

try {
    $protectors = (Get-BitLockerVolume -MountPoint 'C:' -ErrorAction SilentlyContinue).KeyProtector
    if (-not ($protectors | Where-Object KeyProtectorType -eq 'RecoveryPassword')) {
        manage-bde -protectors -add C: -RecoveryPassword | Out-Null
        Write-SecLog "Recovery password protector added"
    }
    if (-not ($protectors | Where-Object KeyProtectorType -eq 'Password')) {
        Write-Host "Enter BitLocker startup password (e.g. AdiletLaw2026!) twice:"
        manage-bde -protectors -add C: -Password
        Write-SecLog "Password protector added"
    }
    $status = manage-bde -status C: 2>&1 | Out-String
    if ($status -notmatch 'Used Space Only Encrypted|Fully Encrypted') {
        manage-bde -on C: -EncryptionMethod xts_aes256 -UsedSpaceOnly
        Write-SecLog "manage-bde -on C: initiated (xts_aes256, used-space-only)"
    }
}
catch {
    Write-SecLog "BitLocker step warning: $($_.Exception.Message)" 'WARN'
}

$statusAfter = manage-bde -status C: 2>&1 | Out-String
Add-Content -Path $RecoveryFile -Value ("--- BitLocker status " + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + " ---`n" + $statusAfter)
Write-SecLog "BitLocker status saved to $RecoveryFile"
Write-SecLog "Security baseline finished"

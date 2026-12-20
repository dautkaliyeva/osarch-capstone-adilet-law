<#
.SYNOPSIS
    Onboards a new Adilet Law Partners employee on WIN-LAW01.
.DESCRIPTION
    Creates local user, adds to Users and department group (Adilet-Lawyers,
    Adilet-Assistants, Adilet-Management), creates private folder with NTFS ACL,
    logs actions. Idempotent; supports -WhatIf.
#>
#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z]+([ -][A-Za-z]+)+$')]
    [string]$Name,
    [Parameter(Mandatory = $true)]
    [ValidateSet('Lawyers', 'Assistants', 'Management')]
    [string]$Department,
    [securestring]$Password,
    [string]$DataRoot = 'C:\AdiletData',
    [string]$LogFile = 'C:\AdiletData\Logs\onboarding.log'
)

$ErrorActionPreference = 'Stop'

function Write-AdiletLog {
    param([string]$Message, [string]$Level = 'INFO')
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Write-Host $line
    Add-Content -Path $LogFile -Value $line -WhatIf:$false
}

$logDir = Split-Path -Path $LogFile -Parent
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force -WhatIf:$false | Out-Null
}

$parts      = $Name.Trim() -split '[ -]+'
$userName   = ($parts[0] + $parts[-1].Substring(0, 1)).ToLower()
if ($userName.Length -gt 20) { $userName = $userName.Substring(0, 20) }
$groupName  = "Adilet-$Department"
$userFolder = Join-Path $DataRoot "Users\$userName"

Write-AdiletLog "Onboarding '$Name' as $userName ($Department), WhatIf=$WhatIfPreference, by $env:USERNAME"

if (Get-LocalGroup -Name $groupName -ErrorAction SilentlyContinue) {
    Write-AdiletLog "Group $groupName already exists"
}
elseif ($PSCmdlet.ShouldProcess($groupName, 'Create local group')) {
    New-LocalGroup -Name $groupName -Description "Adilet Law $Department staff" | Out-Null
    Write-AdiletLog "Created group $groupName"
}

if (Get-LocalUser -Name $userName -ErrorAction SilentlyContinue) {
    Write-AdiletLog "User $userName already exists - not changed"
}
elseif ($PSCmdlet.ShouldProcess($userName, "Create local user for '$Name'")) {
    if (-not $Password) {
        $Password = Read-Host -Prompt "Initial password for $userName (min 12 chars)" -AsSecureString
    }
    New-LocalUser -Name $userName -FullName $Name -Password $Password `
        -Description "Adilet Law - $Department" | Out-Null
    & net.exe user $userName /logonpasswordchg:yes | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "net user /logonpasswordchg failed ($LASTEXITCODE)" }
    Write-AdiletLog "Created user $userName (must change password at first logon)"
}

$usersGroup = (Get-LocalGroup -SID 'S-1-5-32-545').Name
foreach ($g in @($usersGroup, $groupName)) {
    if ($PSCmdlet.ShouldProcess("$userName -> $g", 'Add to group')) {
        try {
            Add-LocalGroupMember -Group $g -Member $userName -ErrorAction Stop
            Write-AdiletLog "Added $userName to $g"
        }
        catch {
            if ($_.FullyQualifiedErrorId -like 'MemberExists*') {
                Write-AdiletLog "$userName already in $g"
            }
            else { throw }
        }
    }
}

if (Test-Path $userFolder) {
    Write-AdiletLog "Folder $userFolder already exists"
}
elseif ($PSCmdlet.ShouldProcess($userFolder, 'Create folder')) {
    New-Item -ItemType Directory -Path $userFolder -Force | Out-Null
    Write-AdiletLog "Created folder $userFolder"
}

if ($PSCmdlet.ShouldProcess($userFolder, "Set permissions for $userName")) {
    & icacls.exe $userFolder /inheritance:r /grant:r `
        '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' "${userName}:(OI)(CI)M" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "icacls failed ($LASTEXITCODE)" }
    Write-AdiletLog "Permissions set on $userFolder"
}

Write-AdiletLog "Done: $userName"

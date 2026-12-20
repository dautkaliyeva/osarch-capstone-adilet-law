<#
.SYNOPSIS
    Collects hardware and OS inventory from Adilet Law Windows PCs into a CSV.
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [string[]]$ComputerName = @($env:COMPUTERNAME),
    [string]$OutFile = 'C:\AdiletData\Inventory\inventory.csv'
)

$ErrorActionPreference = 'Stop'
$outDir = Split-Path -Path $OutFile -Parent
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }

$rows = foreach ($pc in $ComputerName) {
    $cim = @{ ErrorAction = 'Stop' }
    if ($pc -ne $env:COMPUTERNAME -and $pc -ne 'localhost') { $cim.ComputerName = $pc }
    try {
        $os   = Get-CimInstance -ClassName Win32_OperatingSystem @cim
        $cs   = Get-CimInstance -ClassName Win32_ComputerSystem @cim
        $bios = Get-CimInstance -ClassName Win32_BIOS @cim
        $cpus = @(Get-CimInstance -ClassName Win32_Processor @cim)
        $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'" @cim

        [pscustomobject]@{
            CollectedAt  = Get-Date -Format 'yyyy-MM-dd HH:mm'
            Computer     = $cs.Name
            Manufacturer = $cs.Manufacturer
            Model        = $cs.Model
            Serial       = $bios.SerialNumber
            CPU          = $cpus[0].Name.Trim()
            Cores        = ($cpus | Measure-Object -Property NumberOfCores -Sum).Sum
            RAM_GB       = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
            C_Size_GB    = [math]::Round($disk.Size / 1GB, 1)
            C_Free_GB    = [math]::Round($disk.FreeSpace / 1GB, 1)
            C_Free_Pct   = [math]::Round(100 * $disk.FreeSpace / $disk.Size, 0)
            OS           = $os.Caption
            OSBuild      = $os.BuildNumber
            LastBoot     = $os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm')
        }
    }
    catch {
        Write-Warning "${pc}: $($_.Exception.Message)"
    }
}

if (-not $rows) { throw 'No inventory collected.' }

$rows | Export-Csv -Path $OutFile -NoTypeInformation -Append -Encoding UTF8
Write-Host "Appended $(@($rows).Count) row(s) to $OutFile"
$rows | Format-Table Computer, Model, Serial, RAM_GB, C_Free_GB, C_Free_Pct, OSBuild -AutoSize

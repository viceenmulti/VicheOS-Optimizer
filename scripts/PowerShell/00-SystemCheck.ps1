[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

function Write-Check {
    param([string]$Name, [string]$Value)
    Write-Output ("{0}: {1}" -f $Name, $Value)
}

try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    $os = Get-CimInstance Win32_OperatingSystem
    $computer = Get-CimInstance Win32_ComputerSystem
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $memoryGb = [math]::Round($computer.TotalPhysicalMemory / 1GB, 1)

    Write-Check 'Product' $os.Caption
    Write-Check 'Version' $os.Version
    Write-Check 'Build' $os.BuildNumber
    Write-Check 'Architecture' $os.OSArchitecture
    Write-Check 'Manufacturer' $computer.Manufacturer
    Write-Check 'Model' $computer.Model
    Write-Check 'Processor' $cpu.Name
    Write-Check 'MemoryGB' $memoryGb
    Write-Check 'Administrator' $isAdmin

    if (-not $isAdmin) {
        Write-Error 'Run this check from an elevated PowerShell session before applying system changes.'
        exit 1
    }

    if ([int]$os.BuildNumber -lt 19045) {
        Write-Warning 'This system is older than the initial VicheOS Windows 10 22H2 target.'
    }

    exit 0
}
catch {
    Write-Error ("System check failed: {0}" -f $_.Exception.Message)
    exit 1
}

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [switch]$Apply,
    [string]$StateDirectory = (Join-Path $env:ProgramData 'VicheOS\Optimizer\State')
)

$ErrorActionPreference = 'Stop'
$UltimatePerformanceGuid = 'e9a42b02-d5df-448d-aa00-03f14749eb61'

function Invoke-PowerCfg {
    param([string[]]$Arguments)
    $output = & powercfg.exe @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ("powercfg failed ({0}): {1}" -f $LASTEXITCODE, ($output -join ' '))
    }
    return $output
}

function Get-SchemeGuid {
    param([object[]]$Output)
    $text = $Output -join "`n"
    if ($text -match '(?i)Power Scheme GUID:\s*([0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12})') {
        return $Matches[1]
    }
    return $null
}

try {
    $os = Get-CimInstance Win32_OperatingSystem
    if ([int]$os.BuildNumber -lt 19045) {
        throw 'Unsupported Windows build. The initial target is Windows 10 22H2 (build 19045) or newer.'
    }

    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Administrator privileges are required.'
    }

    $chassis = Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue
    $portableTypes = @(8, 9, 10, 11, 12, 14, 18, 21)
    $fixedTypes = @(3, 4, 5, 6, 7, 15, 16, 17, 23)
    $isNotebook = $false
    $isDesktop = $false
    if ($chassis -and $chassis.ChassisTypes) {
        $reportedTypes = @($chassis.ChassisTypes)
        $isNotebook = @($reportedTypes | Where-Object { $_ -in $portableTypes }).Count -gt 0
        $isDesktop = -not $isNotebook -and (@($reportedTypes | Where-Object { $_ -in $fixedTypes }).Count -gt 0)
    }

    $batteries = @(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
    $hasBattery = $batteries.Count -gt 0
    $onBattery = $false
    if ($hasBattery) {
        # Win32_Battery status 1 means discharging; 2 means connected to AC.
        $onBattery = @($batteries | Where-Object { $_.BatteryStatus -eq 1 }).Count -gt 0
    }

    $deviceType = if ($isNotebook) { 'Notebook' } elseif ($isDesktop) { 'Desktop' } else { 'Unknown' }
    Write-Output ("Detected device: {0}" -f $deviceType)
    Write-Output ("Battery detected: {0}" -f $hasBattery)
    if ($hasBattery) {
        Write-Output ("Currently on battery: {0}" -f $onBattery)
    }

    $powerOutput = Invoke-PowerCfg -Arguments @('/getactivescheme')
    $originalGuid = Get-SchemeGuid -Output $powerOutput
    if (-not $originalGuid) {
        throw 'Could not determine the active power scheme.'
    }

    if (-not $isDesktop) {
        if ($isNotebook -and $onBattery) {
            Write-Output 'Safe skip: notebook is running on battery. The current power plan was left unchanged.'
        }
        elseif ($isNotebook) {
            Write-Output 'Safe skip: notebook detected. The current plan was left unchanged until AC/DC-aware tuning is implemented.'
        }
        else {
            Write-Output 'Safe skip: device chassis could not be classified confidently. No power-plan changes were made.'
        }
        Write-Output ("Current plan: {0}" -f $originalGuid)
        exit 0
    }

    $schemesOutput = Invoke-PowerCfg -Arguments @('/list')
    $ultimateGuid = $null
    foreach ($line in $schemesOutput) {
        if ($line -match '(?i)Power Scheme GUID:\s*([0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}).*Ultimate Performance') {
            $ultimateGuid = $Matches[1]
            break
        }
    }

    if (-not $Apply) {
        Write-Output ("Current plan: {0}" -f $originalGuid)
        Write-Output ("Ultimate Performance plan: {0}" -f $(if ($ultimateGuid) { $ultimateGuid } else { 'not present; can be created from the Windows template' }))
        Write-Output 'Preview only. No power settings were changed. Re-run with -Apply to proceed.'
        exit 0
    }

    if (-not $ultimateGuid) {
        $duplicateOutput = Invoke-PowerCfg -Arguments @('/duplicatescheme', $UltimatePerformanceGuid)
        $ultimateGuid = Get-SchemeGuid -Output $duplicateOutput
        if (-not $ultimateGuid) {
            throw 'Windows did not return the new Ultimate Performance scheme identifier.'
        }
    }

    New-Item -ItemType Directory -Path $StateDirectory -Force | Out-Null
    $statePath = Join-Path $StateDirectory 'power-plan.json'

    if (-not (Test-Path $statePath)) {
        $state = [ordered]@{
            Product = 'VicheOS Optimizer'
            SavedAt = (Get-Date).ToString('o')
            DeviceType = $deviceType
            OriginalActiveScheme = $originalGuid
            OptimizerScheme = $ultimateGuid
            WindowsBuild = $os.BuildNumber
        }
        $state | ConvertTo-Json | Set-Content -Path $statePath -Encoding UTF8
    }

    if ($PSCmdlet.ShouldProcess($ultimateGuid, 'Activate Ultimate Performance power plan')) {
        Invoke-PowerCfg -Arguments @('/setactive', $ultimateGuid) | Out-Null
        $verify = Get-SchemeGuid -Output (Invoke-PowerCfg -Arguments @('/getactivescheme'))
        if ($verify -ne $ultimateGuid) {
            throw 'Power plan activation could not be verified.'
        }
    }

    Write-Output 'Ultimate Performance is active.'
    Write-Output ("Previous plan saved to: {0}" -f $statePath)
    exit 0
}
catch {
    Write-Error ("Power plan operation failed: {0}" -f $_.Exception.Message)
    exit 2
}

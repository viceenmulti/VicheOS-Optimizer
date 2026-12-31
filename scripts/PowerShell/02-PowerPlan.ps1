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

    $powerOutput = Invoke-PowerCfg -Arguments @('/getactivescheme')
    $activeLine = ($powerOutput | Out-String)
    if ($activeLine -notmatch '([0-9a-fA-F-]{36})') {
        throw 'Could not determine the active power scheme.'
    }
    $originalGuid = $Matches[1]

    $schemesOutput = Invoke-PowerCfg -Arguments @('/list')
    $schemesText = $schemesOutput | Out-String
    $ultimateGuid = $null

    foreach ($line in $schemesOutput) {
        if ($line -match '([0-9a-fA-F-]{36}).*Ultimate Performance') {
            $ultimateGuid = $Matches[1]
            break
        }
    }

    if (-not $ultimateGuid) {
        Write-Output 'Ultimate Performance is not currently listed. It can be created from the Windows built-in template.'
        if (-not $Apply) {
            Write-Output 'Preview only. Re-run with -Apply to create and activate the plan.'
            exit 0
        }

        if ($PSCmdlet.ShouldProcess('Windows power settings', 'Create Ultimate Performance plan')) {
            $duplicateOutput = Invoke-PowerCfg -Arguments @('/duplicatescheme', $UltimatePerformanceGuid)
            $duplicateText = $duplicateOutput | Out-String
            if ($duplicateText -notmatch '([0-9a-fA-F-]{36})') {
                throw 'Windows did not return the new power scheme identifier.'
            }
            $ultimateGuid = $Matches[1]
        }
    }

    if (-not $Apply) {
        Write-Output ("Current plan: {0}" -f $originalGuid)
        Write-Output ("Ultimate Performance plan: {0}" -f $(if ($ultimateGuid) { $ultimateGuid } else { 'not available' }))
        Write-Output 'Preview only. No power settings were changed. Re-run with -Apply to proceed.'
        exit 0
    }

    if (-not $ultimateGuid) {
        throw 'Ultimate Performance could not be located or created.'
    }

    New-Item -ItemType Directory -Path $StateDirectory -Force | Out-Null
    $statePath = Join-Path $StateDirectory 'power-plan.json'

    $state = [ordered]@{
        Product = 'VicheOS Optimizer'
        SavedAt = (Get-Date).ToString('o')
        OriginalActiveScheme = $originalGuid
        OptimizerScheme = $ultimateGuid
        WindowsBuild = $os.BuildNumber
    }

    if (-not (Test-Path $statePath)) {
        $state | ConvertTo-Json | Set-Content -Path $statePath -Encoding UTF8
    }

    if ($PSCmdlet.ShouldProcess($ultimateGuid, 'Activate Ultimate Performance power plan')) {
        Invoke-PowerCfg -Arguments @('/setactive', $ultimateGuid) | Out-Null
        $verify = (Invoke-PowerCfg -Arguments @('/getactivescheme') | Out-String)
        if ($verify -notmatch [regex]::Escape($ultimateGuid)) {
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

[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [string]$StateDirectory = (Join-Path $env:ProgramData 'VicheOS\Optimizer\State')
)

$ErrorActionPreference = 'Stop'

try {
    $statePath = Join-Path $StateDirectory 'power-plan.json'
    if (-not (Test-Path $statePath)) {
        throw 'No saved VicheOS power-plan state was found.'
    }

    $state = Get-Content -Path $statePath -Raw | ConvertFrom-Json
    $guid = [string]$state.OriginalActiveScheme
    if ($guid -notmatch '^[0-9a-fA-F-]{36}$') {
        throw 'The saved power scheme identifier is invalid.'
    }

    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Administrator privileges are required.'
    }

    if ($PSCmdlet.ShouldProcess($guid, 'Restore original power plan')) {
        & powercfg.exe /setactive $guid
        if ($LASTEXITCODE -ne 0) {
            throw 'Windows could not reactivate the original power plan. It may have been removed.'
        }
        $verify = (& powercfg.exe /getactivescheme 2>&1 | Out-String)
        if ($verify -notmatch [regex]::Escape($guid)) {
            throw 'Restoration could not be verified.'
        }
    }

    Write-Output 'Original power plan restored.'
    exit 0
}
catch {
    Write-Error ("Power plan restoration failed: {0}" -f $_.Exception.Message)
    exit 2
}

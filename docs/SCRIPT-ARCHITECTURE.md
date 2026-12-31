# VicheOS Optimizer — Script Architecture

Initial target: Windows 10 22H2 Pro x64. The optimizer is intended for both desktop PCs and notebooks.

## Execution model

The UI must never contain optimization logic itself. It launches documented PowerShell scripts, captures their exit codes and output, and presents progress and results. Scripts must be independently testable and safe to run more than once where practical.

All system-changing scripts must:
- Check elevation and supported Windows versions.
- Explain the intended change in documentation and log what they do.
- Save the original value before changing it.
- Verify the result after changing it.
- Return a non-zero exit code on failure.
- Avoid silently disabling Microsoft Defender, Windows Update, the Microsoft Store, networking, audio, drivers, DirectX, .NET, or anti-cheat dependencies.
- Never download or install software during the offline first-run flow.

## Planned scripts

| Script | Responsibility | Profile |
|---|---|---|
| 00-SystemCheck.ps1 | Detect Windows version, architecture, elevation, hardware and power source | Both |
| 01-Backup.ps1 | Save relevant original settings and create a restore point when available | Both |
| 02-PowerPlan.ps1 | Detect device type and offer a suitable performance power configuration | Both |
| 03-GameMode.ps1 | Review Game Mode and related supported settings | Both |
| 04-BackgroundApps.ps1 | Apply documented background-app settings | Extreme, opt-in |
| 05-VisualEffects.ps1 | Adjust selected visual effects | Both |
| 06-Startup.ps1 | Report startup apps; changes require user selection | Both |
| 07-Privacy.ps1 | Apply safe, documented privacy settings | Both |
| 08-Cleanup.ps1 | Clean safe temporary files only | Both |
| 09-Validation.ps1 | Verify applied settings and produce a report | Both |
| 10-Restore.ps1 | Restore settings saved by this optimizer where possible | Both |

## Device and power policy

The optimizer must distinguish desktop PCs from notebooks using hardware chassis information, and must inspect battery/power status when available.

- **Desktop:** Ultimate Performance may be offered as an optional profile. It must be detected or created from the built-in Windows template, and the previous active scheme must be saved before activation.
- **Notebook on AC power:** The first implementation detects and reports the power source but does not automatically replace the active scheme. A later AC-aware implementation may tune plugged-in behavior while preserving battery behavior separately.
- **Notebook on battery:** Never activate Ultimate Performance automatically. Preserve the current plan and battery-oriented behavior.
- **Unknown device or unavailable battery telemetry:** Do not assume the device is a desktop. Report the uncertainty and make no power-plan change.

The initial implementation must not modify processor minimum/maximum states, sleep/hibernation policy, lid behavior, or battery thresholds. Selecting a power scheme can affect both AC and DC behavior, so notebooks require a dedicated AC/DC-aware design before any automatic plan switch.

## Exit codes

- 0: completed successfully, previewed, or safely skipped
- 1: validation or prerequisite failure
- 2: operation failed
- 3: user declined or operation was intentionally skipped

## Current implementation status

The system-check and power-plan foundation scripts are being introduced initially. Other scripts remain planned until each action has been reviewed and tested. Power-plan behavior is deliberately conservative on notebooks.

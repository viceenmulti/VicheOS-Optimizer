# VicheOS Optimizer — Script Architecture

Initial target: Windows 10 22H2 Pro x64.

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
| 02-PowerPlan.ps1 | Offer and apply a suitable performance power plan | Both |
| 03-GameMode.ps1 | Review Game Mode and related supported settings | Both |
| 04-BackgroundApps.ps1 | Apply documented background-app settings | Extreme, opt-in |
| 05-VisualEffects.ps1 | Adjust selected visual effects | Both |
| 06-Startup.ps1 | Report startup apps; changes require user selection | Both |
| 07-Privacy.ps1 | Apply safe, documented privacy settings | Both |
| 08-Cleanup.ps1 | Clean safe temporary files only | Both |
| 09-Validation.ps1 | Verify applied settings and produce a report | Both |
| 10-Restore.ps1 | Restore settings saved by this optimizer where possible | Both |

## Power plan policy

The Ultimate Performance scheme is not guaranteed to exist on every Windows installation or device. The power script must detect it, preserve the previous active scheme, and avoid forcing a desktop-oriented plan on battery-powered devices without explicit confirmation. It must not change processor minimum/maximum states or sleep/hibernation policy in this first implementation.

## Exit codes

- 0: completed successfully
- 1: validation or prerequisite failure
- 2: operation failed
- 3: user declined or operation was intentionally skipped

## Current implementation status

Only the system-check and power-plan foundation scripts are being introduced initially. Other scripts remain planned until each action has been reviewed and tested.

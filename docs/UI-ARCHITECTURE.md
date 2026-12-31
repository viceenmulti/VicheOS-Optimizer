# VicheOS Optimizer — UI Architecture

## Technology

- C# and WPF.
- .NET 10 for Windows during development.
- Publish strategy will be selected before ISO integration; prefer a self-contained deployment so the installed OS does not need a separately installed .NET desktop runtime.

## Visual direction

- Dark charcoal/black surfaces.
- Red as the primary accent, used sparingly.
- Clean geometric typography and restrained animations.
- Clear contrast and readable controls.
- No imitation of Windows Settings or third-party optimizer branding.

## Main navigation

1. **Inicio:** device summary, Windows build, profile status, and readiness.
2. **Optimización:** Gaming and Gaming Extreme profiles, with a review screen before applying.
3. **Herramientas:** individual optimization modules and their explanations.
4. **Diagnóstico:** session status, warnings, errors, and validation results.
5. **Restauración:** available backups and supported restore actions.
6. **Configuración:** language, log location, and application preferences.

## First-run flow

1. Launch and initialize local resources.
2. Run read-only system checks.
3. Display detected device type, Windows version, power source, and prerequisite status.
4. Let the user choose Gaming or Gaming Extreme.
5. Show every proposed change and its impact.
6. Require explicit confirmation.
7. Execute operations sequentially with progress reporting.
8. Verify each operation and report successes, skips, failures, and rollback outcomes.

## Separation of responsibilities

- WPF views display state and collect user choices.
- View models coordinate UI state and progress.
- A process service launches local PowerShell scripts and captures output and exit codes.
- A diagnostics service writes session logs and structured reports.
- Scripts own system changes; the UI must not duplicate optimization logic.

## Safety and offline operation

- All first-run scripts and resources must be included locally with the application/ISO.
- No network access is required for first-run optimization.
- No download or installation occurs without explicit user action.
- Required Windows components and dependencies such as DirectX, .NET, drivers, audio, networking, and anti-cheat prerequisites must be preserved.

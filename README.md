# VicheOS Optimizer

Official post-installation optimizer for VicheOS.

## Purpose

VicheOS Optimizer helps users configure a Windows installation for gaming through two guided profiles:

- **Gaming** — balanced gaming-focused configuration while retaining useful Windows features.
- **Gaming Extreme** — a more minimal configuration with more aggressive, clearly explained changes.

## Design principles

- Require explicit user confirmation before applying any changes.
- Explain every change before it is applied.
- Never install software or remove components silently.
- Work offline using resources bundled with the VicheOS installation.
- Preserve Windows Update, Microsoft Defender, Microsoft Store, DirectX, .NET, drivers, networking, audio, USB, Bluetooth, and game/anti-cheat compatibility unless a future, tested option explicitly says otherwise.
- Make changes cautiously and provide rollback where technically possible.

## Visual identity

The official VicheOS visual identity uses a black, gray, and red palette, with a clean geometric **Viche OS** wordmark. The approved wallpaper is the reference for the application's visual direction. Avoid crowns, exaggerated lettering, and overly synthetic-looking effects.

## Planned first-run flow

1. Detect the Windows version and system state.
2. Show the available profiles and the changes each one proposes.
3. Let the user review and customize supported options.
4. Require explicit confirmation.
5. Apply the selected configuration with visible progress and clear results.

## Development status

Early planning. The application framework, UI, and individual optimization actions have not been implemented yet.

## Compatibility target

Initial target: VicheOS based on Windows 10 22H2 Pro x64.

## Safety

This project will not use hidden installations, undisclosed registry edits, or forced removal of Windows components. Every optimization must be documented and tested before being included in a profile.

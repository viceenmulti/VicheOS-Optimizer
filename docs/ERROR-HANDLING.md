# VicheOS Optimizer — Error Handling and Diagnostics

## Goals

The optimizer must explain failures clearly, preserve diagnostic evidence, and avoid leaving Windows in a partially modified state without reporting it.

## Diagnostic layers

1. **Preflight checks:** OS edition/build, architecture, administrator status, required Windows components, available disk space, device classification, power source, and script files.
2. **Operation checks:** validate inputs and prerequisites before each change; capture command output and native exit codes.
3. **Post-change verification:** read the setting back and compare it with the requested value.
4. **Recovery:** restore the saved previous value when a change fails and a safe rollback is available.
5. **Final report:** summarize successful, skipped, failed, and rolled-back operations.

## Logging

- Store logs under `%ProgramData%\VicheOS\Optimizer\Logs`.
- Use one session ID per optimizer run.
- Record timestamp, severity, component, operation, result, exit code, and a concise message.
- Never write passwords, tokens, personal documents, or unrelated user data to logs.
- Keep a readable session log and a structured JSON diagnostic report.
- If the log directory cannot be created, report that clearly and continue only with non-destructive checks.

## Severity levels

- **INFO:** normal progress and successful checks.
- **WARNING:** optional feature unavailable, unsupported device telemetry, or safe skip.
- **ERROR:** an operation failed or verification did not match.
- **CRITICAL:** a required safety check failed or the system may be in an inconsistent state.

## Error handling rules

- Every PowerShell script returns a documented exit code.
- Capture both standard output and standard error.
- Check native process exit codes; PowerShell's error preference alone is not sufficient for native executables.
- Never report success until the post-change verification passes.
- Before modifying a setting, save its original value where possible.
- On failure, attempt only the specific rollback associated with that operation.
- If rollback fails, mark the session as requiring attention and show the saved recovery location.
- Do not automatically reboot, shut down, disable security, or remove system components.
- A user cancellation is a skipped operation, not a system error.

## Session result

Each operation reports one of: `Success`, `Skipped`, `Failed`, `RolledBack`, or `NeedsAttention`.

The final session report includes:
- Windows version/build and architecture.
- Detected device class and power source, when available.
- Selected profile.
- Operations attempted and their outcomes.
- Errors and warnings with actionable explanations.
- Backup and log locations.
- Whether a restart is recommended (never forced).

## UI behavior

The interface must show progress and the current operation. Errors must be human-readable, with an expandable technical detail section. Provide buttons to open the log folder and copy diagnostic details. Do not show raw stack traces as the only explanation.

## Testing requirement

The diagnostics framework is not considered validated until tested in the target Windows 10 22H2 virtual machine with simulated missing prerequisites, denied permissions, command failures, verification mismatches, and rollback failures.

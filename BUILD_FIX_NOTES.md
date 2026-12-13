# GAME-UCUP Build Fix

## Diagnosis from Build Report 21
The workflow stopped before Godot import/export. The report shows `godot: command not found`, missing export templates, and missing debug keystore. Java 17 and Android SDK packages were partially present. The report did not include the stage-specific install logs, so the exact original download/SDK-manager failure cannot be proven from that report alone.

## Changes
- Android SDK installation now resolves `sdkmanager` from PATH or the Android SDK cmdline-tools directory and prints a clear error if unavailable.
- Godot 4.4.1 and its matching export templates are downloaded with retries, checked, installed, and verified before import/export.
- Template extraction handles both common archive directory layouts.
- Existing debug-keystore creation step remains in place.

## Next step
Commit and push this project to GitHub, then run Actions > Android Build with Detailed Failure Report > Run workflow. If it fails again, download the new `GAME-UCUP-Build-Report-*` artifact; the per-stage logs will identify the first failing command.

# DiskCheck: Windows 11 Safe Disk & Storage Health Audit

This repository holds two things:

1. **`disk-health/`**: the runnable tool (v2.4.0). Clone or download the repo and run
   `disk-health\Invoke-SafeDiskHealthCheck.cmd`. It asks for UAC elevation itself.
   The folder is self-contained, so you can also copy just `disk-health\` to another PC.
2. **The audit web app** (`src/`, `index.html`): a React/Vite viewer. `public/assets/aistudio/`
   holds its older v2.3.81 snapshot of the scripts and is not used to run the tool.

## Running the tool

```
disk-health\Invoke-SafeDiskHealthCheck.cmd [/ForcePS5] [/NoLog] [/NoWT] [/AllowScroll] [/NonInteractive]
```

| Folder | What it holds |
| --- | --- |
| `disk-health\components\` | The six disk-health checks |
| `disk-health\shared\` | Shared sub-components v1.0.0, copied verbatim from `LukeNolet/Powershell-sub-components-`. Don't edit them here: change them in that repo, then copy them again. |
| `disk-health\doc\` | README, CHANGELOG, technician guide PDF |

Exit codes: `0` healthy or warnings only, `1` runtime error or UAC declined, `2` critical findings.

## Checks

`bun test src` runs static checks on `disk-health/`: every file the launcher loads exists, every
`Toolkit`/`DiskHealth` function called is defined, and scripts are ASCII with CRLF endings.

## Shared launcher, switches and exit codes

The `.cmd` launcher part of `disk-health/Invoke-SafeDiskHealthCheck.cmd` is the shared **LAUNCHER v1** block from
[Powershell-sub-components](https://github.com/LukeNolet/Powershell-sub-components-/tree/main/launcher),
the same in every toolkit repo. Run any script with `/?` to list its switches.

| Switch | Effect |
| :--- | :--- |
| `/ForcePS5` | Use Windows PowerShell 5.1 even if PowerShell 7 is installed |
| `/NonInteractive` | No prompts or pauses; exits with code `1` instead of asking for UAC |
| `/NoWT` | Stay in the current console instead of reopening in Windows Terminal |
| `/NoLog` | Do not write a log file |
| `/AllowScroll` | Keep normal scrollback during the run (the no-scroll screen is the default) |
| `/?` | Show usage and exit |

Switches accept `/` or `-` and are forwarded through UAC and the Windows Terminal handoff.
Unknown switches print a warning instead of being ignored silently. UAC defaults to
**Yes** after 60 seconds.

Standard exit codes: `0` OK or warnings only, `1` script error / not admin / UAC
declined / payload marker missing / PowerShell not found, `2` blocked or critical
finding, `3` and up tool-specific. DiskCheck uses `2` for a critical disk finding.

If the run ends while the no-scroll screen is active (for example PowerShell is
killed), the launcher restores the normal screen and prints the captured output so it
can still be scrolled and copied.

Every pull request runs `.github/workflows/verify-toolkit.yml`: `tools/verify-toolkit.mjs`
(ASCII and CRLF, launcher block identical to `tools/launcher-block.cmd`, versions in
agreement, known-bad patterns) and `tools/Test-ToolkitLaunchers.ps1` on Windows
(`/?` smoke test, every payload and `.ps1` parsed with PowerShell 5.1 and 7). To pick
up a new launcher version, copy `launcher/launcher-block.cmd` from the sub-components
repo to `tools/` and run `node tools/sync-launcher.mjs`.

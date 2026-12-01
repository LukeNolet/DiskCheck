# Instructions for AI assistants (Gemini and others)

Read this file, and the toolkit-wide rules in
[Powershell-sub-components GEMINI.md](https://github.com/LukeNolet/Powershell-sub-components-/blob/main/GEMINI.md),
before you change anything here or regenerate the PDF, images or the web app. When a
chat request disagrees with these rules, ask the owner first.

## Shared components: one source of truth

The anchor for every shared piece is
**https://github.com/LukeNolet/Powershell-sub-components-** (branch `main`). The shared
PowerShell components, the `LAUNCHER v1` block, `tools/verify-toolkit.mjs`,
`tools/sync-components.mjs`, `tools/Test-ToolkitLaunchers.ps1` and the workflow template
all come from there, and its `README.md` lists the current version of each component.

- Never edit a shared component, the launcher block or the shared tools in this
  repository. Change them in the shared repository, then copy the file here unchanged
  and run `node tools/sync-components.mjs` to refresh the embedded copies.
- Before you change a script or regenerate documents, compare the `Version` header of
  each file under `components/shared/` with the catalogue in the shared README. If they
  differ, say so and update from the shared repository instead of patching here.
- If this file and the shared `GEMINI.md` disagree on a toolkit-wide rule, the shared
  `GEMINI.md` wins.

## What this repository is

A read-only disk health check for Windows 10 and 11. The repository files on `main`
are the source of truth. Copies in a web app, AI Studio project or chat may be stale.

| Path | What it is |
| --- | --- |
| `Invoke-SafeDiskHealthCheck.cmd` | The only runnable file. Standalone, in the repository root |
| `components\*.ps1` | Source of the six checks and the entry point (`DiskHealth-Main.ps1`) |
| `components\shared\*.ps1` | Verbatim copies of the shared toolkit components. Never edit here |
| `docs\Windows11_DiskHealth_Guide.pdf` | Technician guide |
| `src\`, `index.html` | React/Vite viewer. Its findings and diff pages describe the old v2.3.x release on purpose |

## How the code is built

- Every function this tool defines uses the `Dc` noun prefix (`Get-DcPhysicalDiskSummary`),
  set as `functionPrefix` in `toolkit.json` and checked by `tools/verify-toolkit.mjs`.
  Module files never call `exit`. `Invoke-DcChecks` is the host entry (work only, returns a
  result); `Invoke-DcTool` is the standalone session. Rules: shared `docs/ARCHITECTURE.md`.

- The `.cmd` is the shared `LAUNCHER v1` block (never edited here), then
  `#===PS1_START===`, then the components pasted between
  `# >>> COMPONENT <path>` and `# <<< COMPONENT <path>` lines.
- Edit only `components\*.ps1`, then run `node tools/sync-components.mjs`. Never edit
  code between the markers inside the `.cmd`; CI fails if they differ.
- Runs on Windows PowerShell 5.1 and PowerShell 7, `Set-StrictMode -Version 2.0`,
  7-bit ASCII, CRLF.

## Facts that must stay exactly as they are

- The tool is read-only. It must never run `chkdsk /f`, `/r`, `/x`, `/spotfix`,
  `fsutil dirty set`, `Repair-Volume`, `Optimize-Volume` or anything that writes to a
  disk. `npm test` fails if a repair switch appears. Because nothing risky runs, there
  is no typed confirmation; if a repair step is ever added it must ask the operator to
  type `REPAIR` through `Read-ToolkitTypedConfirmation`.
- Six steps, in this order: physical disks, reliability counters, fixed volumes,
  BitLocker, storage events (14 days), `chkdsk /scan`.
- Thresholds: wear 80%, temperature 65 C, free space 10% critical and 15% warning,
  memory warning below 256 MB free (512 MB recommended).
- chkdsk exit codes: `0` no errors, `1` errors found and fixed, `2` cleanup pending,
  `3` could not check or errors not fixed. Only `3` is critical.
- Tool exit codes: `0` healthy or warnings, `1` error, `2` critical. Do not add codes.

## Regenerating the PDF, images or web app

Do:
- Take every step name, threshold, switch, exit code and version from the files on
  `main`. The version is the newest `CHANGELOG.md` entry and must equal `TOOL_VERSION`
  in the `.cmd` and `version` in `package.json`.
- Show the file at the repository root: `Invoke-SafeDiskHealthCheck.cmd`. There is no
  `disk-health\` folder any more.
- Show the running indicator as it is: `[HH:mm:ss] Step N of 6: ...` lines and a window
  title like `[/ RUNNING 01:42 6/6 37%] Disk health check - ...`. No progress bar.
- Keep the PDF at `docs\Windows11_DiskHealth_Guide.pdf`. Its source page must list the
  pages in the README `## Sources` section, in the same format.
- Run `npm test` and `npm run lint` after changing `src\`.

Do not:
- Do not describe any step as a repair, or suggest the tool fixes the disk.
- Do not invent event IDs, thresholds, Microsoft statements or acronyms. Spell out each
  approved acronym on first use (for example SMART, NTFS, WHEA).
- Do not add hashed copies of scripts under `public\`.
- Do not change `.cmd` or `.ps1` files while regenerating documentation.

## Checks before you hand back work

```
node tools/sync-components.mjs --check
node tools/verify-toolkit.mjs
npm test
npm run lint
pwsh -File tools/Test-ToolkitLaunchers.ps1     # Windows only
pwsh -File tests/Invoke-PesterTests.ps1        # Pester unit tests; add tests for every new function
```

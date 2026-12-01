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

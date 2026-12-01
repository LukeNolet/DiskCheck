# DiskCheck: Windows 11 Safe Disk & Storage Health Audit

This repository holds two things:

1. **`disk-health/`**: the runnable v2.3.83 tool. Clone or download the repo, then run
   `disk-health\Invoke-SafeDiskHealthCheck.cmd` (it self-elevates through UAC).
2. **The audit web app** (`src/`, `index.html`): a React/Vite viewer that shows each fix
   as an original-vs-fixed diff, a simulator and a reference guide.

## Running the tool

```
disk-health\Invoke-SafeDiskHealthCheck.cmd [/ForcePS5] [/NoLog] [/NoWT] [/AllowScroll] [/NonInteractive] [/?]
```

The launcher dot-sources the six checks in `disk-health\components\`. It also looks for the
shared toolkit core in `..\shared\` (`Toolkit-Common.ps1`, `Toolkit-DebugLog.ps1`,
`Toolkit-SessionGuards.ps1`). That folder is not part of this repo; when it is absent the
launcher uses its built-in standalone helpers, so the tool runs from a plain clone.

Exit codes: `0` healthy or minor warnings, `1` runtime error or UAC declined, `2` critical findings.
See `disk-health\doc\README.md` and `disk-health\doc\Windows11_DiskHealth_Guide.pdf`.

## Keeping the two in sync

The scripts in `disk-health/` must match the fixed content in `src/data/fixedFiles.ts`.
`src/data/diskHealthFiles.test.ts` fails if they drift (`bun test src`).

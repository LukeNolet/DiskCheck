# DiskCheck: Windows 11 Safe Disk & Storage Health Audit

This repository holds two things:

1. **`disk-health/`**: the tool's scripts (v2.3.81 launcher, v2.3.82 docs) under their real names.
2. **The audit web app** (`src/`, `index.html`): a React/Vite viewer. It serves hashed copies of
   the same files from `public/assets/aistudio/`.

## Running the tool

```
disk-health\Invoke-SafeDiskHealthCheck.cmd [/ForcePS5] [/NoLog] [/NoWT] [/AllowScroll] [/NonInteractive]
```

The launcher dot-sources the six checks in `disk-health\components\` and **requires** the shared
toolkit core in `..\shared\` (`Toolkit-Common.ps1`, `Toolkit-DebugLog.ps1`,
`Toolkit-SessionGuards.ps1`). That folder is not in this repo yet, so the launcher currently
stops with `Missing required shared component`. The shared core is being built in
`LukeNolet/Powershell-sub-components-`. It must provide `Get-SafeProp`, `Write-ToolkitUI`,
`Write-ToolkitDebug`, `Initialize-ToolkitDebugLog`, `Stop-ToolkitDebugLog`,
`Enter-RepairSessionGuards`, `Exit-RepairSessionGuards`, `Update-RepairProgressBar`,
`Set-RepairTaskbarProgress` and `Wait-ToolkitExitKey`.

## Keeping the two copies in sync

`src/data/diskHealthFiles.test.ts` fails if any file in `disk-health/` differs from its copy in
`public/assets/aistudio/` (`bun test src`).

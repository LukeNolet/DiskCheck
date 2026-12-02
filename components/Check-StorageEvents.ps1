# ============================================================================
# Component : Check-StorageEvents
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-Log.ps1 (Write-ToolkitDebugOnly)
# Purpose   : Critical, error and warning events from the storage drivers and
#             the file system in the System log for the last N days. Each
#             provider is queried on its own, so a provider that does not exist
#             on this PC, or a busy provider, cannot hide the others. Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

# Storage stack providers in the System log. Ntfs events come from both the classic
# "Ntfs" source and "Microsoft-Windows-Ntfs".
$script:DiskHealthEventProviders = @('disk', 'Ntfs', 'Microsoft-Windows-Ntfs', 'stornvme', 'storahci', 'storport', 'volsnap')

function Get-DcRecentStorageIoEvents {
    param(
        [int]$Days = 14,
        [int]$MaxPerProvider = 200
    )
    $since = (Get-Date).AddDays(-$Days)
    $all = [System.Collections.Generic.List[object]]::new()
    foreach ($p in $script:DiskHealthEventProviders) {
        $filter = @{ LogName = 'System'; ProviderName = $p; Level = @(1, 2, 3); StartTime = $since }
        try {
            foreach ($e in @(Get-WinEvent -FilterHashtable $filter -MaxEvents $MaxPerProvider -ErrorAction Stop)) { $all.Add($e) }
        } catch {
            # "No events were found" and "no provider" both land here; neither is a problem.
            Write-ToolkitDebugOnly ('[DEBUG] ' + $p + ': ' + $_.Exception.Message)
        }
    }
    return @($all)
}

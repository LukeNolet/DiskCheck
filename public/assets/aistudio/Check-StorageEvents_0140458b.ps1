Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-RecentStorageIoEvents {
    param([int]$Days = 14)
    $since = (Get-Date).AddDays(-$Days)
    try {
        $evFilter = @{ LogName = 'System'; StartTime = $since; Id = @(7, 51, 55, 98, 129, 153, 157, 1, 17, 18, 19) }
        [object[]]$ioEvs = @(Get-WinEvent -FilterHashtable $evFilter -MaxEvents 250 -ErrorAction Stop | Where-Object {
            $_.ProviderName -match '^(disk|ntfs|stornvme|storahci|volsnap|Microsoft-Windows-WHEA-Logger)$'
        })
        return $ioEvs
    } catch {
        return @()
    }
}

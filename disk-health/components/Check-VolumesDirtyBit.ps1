Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-FixedVolumeDirtySummary {
    $results = New-Object System.Collections.Generic.List[object]
    [object[]]$vols = @(Get-CimInstance -ClassName Win32_Volume -Filter 'DriveType=3' -ErrorAction SilentlyContinue | Where-Object { -not [string]::IsNullOrWhiteSpace($_.DriveLetter) } | Sort-Object DriveLetter)
    foreach ($v in $vols) {
        $dl        = [string]$v.DriveLetter
        $fs        = [string](Get-SafeProp $v 'FileSystem' 'Unknown')
        $capBytes  = [double](Get-SafeProp $v 'Capacity' 0)
        $freeBytes = [double](Get-SafeProp $v 'FreeSpace' 0)
        $hasCap    = ($capBytes -gt 0)
        $capGB     = if ($hasCap) { [math]::Round(($capBytes / 1GB), 1) } else { 0 }
        $freeGB    = if ($hasCap) { [math]::Round(($freeBytes / 1GB), 1) } else { 0 }
        # Compute percentage from raw bytes prior to GB rounding to prevent drift on smaller partitions
        $pct       = if ($hasCap) { [math]::Round((($freeBytes / $capBytes) * 100), 1) } else { $null }

        $dirty       = Get-SafeProp $v 'DirtyBitSet' $null
        $dirtySource = if ($null -ne $dirty) { 'Win32_Volume' } else { 'Unverified' }

        # Guard native 2>&1 call against ErrorActionPreference=Stop terminating on stderr
        $fsOut = ''
        $prevEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            $fsOut = (@(& "$env:SystemRoot\System32\fsutil.exe" dirty query $dl 2>&1)) -join ' '
        } catch {
            $fsOut = 'fsutil invocation failed: ' + $_.Exception.Message
        } finally {
            $ErrorActionPreference = $prevEap
        }

        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('fsutil dirty query ' + $dl + ' => ' + $fsOut)
        }

        # Fallback or cross-check using fsutil output when Win32_Volume.DirtyBitSet is null or stale
        if ($fsOut -match 'is\s+Dirty' -and $fsOut -notmatch 'is\s+NOT\s+Dirty') {
            $dirty = $true
            $dirtySource = if ($dirtySource -eq 'Win32_Volume') { 'Win32_Volume+fsutil' } else { 'fsutil' }
        } elseif ($null -eq $dirty -and $fsOut -match 'is\s+NOT\s+Dirty') {
            $dirty = $false
            $dirtySource = 'fsutil'
        }

        $results.Add([PSCustomObject]@{
            DriveLetter = $dl
            FileSystem  = $fs
            CapacityGB  = $capGB
            FreeGB      = $freeGB
            FreePct     = $pct
            DirtyBitSet = $dirty
            DirtySource = $dirtySource
        })
    }
    return @($results)
}
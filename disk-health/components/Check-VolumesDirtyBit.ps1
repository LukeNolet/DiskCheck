Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-FixedVolumeDirtySummary {
    $results = New-Object System.Collections.Generic.List[object]
    [object[]]$vols = @(Get-CimInstance -ClassName Win32_Volume -Filter 'DriveType=3' -ErrorAction SilentlyContinue | Where-Object { -not [string]::IsNullOrWhiteSpace($_.DriveLetter) } | Sort-Object DriveLetter)
    foreach ($v in $vols) {
        $dl     = [string]$v.DriveLetter
        $fs     = [string](Get-ToolkitSafeProperty -InputObject $v -PropertyName 'FileSystem' -DefaultValue 'Unknown')
        $capGB  = if ($v.Capacity -gt 0) { [math]::Round(($v.Capacity / 1GB), 1) } else { 0 }
        $freeGB = if ($v.FreeSpace -gt 0) { [math]::Round(($v.FreeSpace / 1GB), 1) } else { 0 }
        $pct    = if ($capGB -gt 0) { [math]::Round((($freeGB / $capGB) * 100), 1) } else { 0 }
        $dirty  = Get-ToolkitSafeProperty -InputObject $v -PropertyName 'DirtyBitSet' -DefaultValue $null
        # Invoke-ToolkitNativeCommand: stderr cannot throw NativeCommandError under ErrorActionPreference=Stop
        $fsRes  = Invoke-ToolkitNativeCommand -FilePath "$env:SystemRoot\System32\fsutil.exe" -Arguments @('dirty', 'query', $dl)
        $fsOut  = ($fsRes.Output -join ' ')
        Write-ToolkitDebugOnly ('[DEBUG] fsutil dirty query ' + $dl + ' (rc=' + $fsRes.ExitCode + ') => ' + $fsOut)
        $results.Add([PSCustomObject]@{
            DriveLetter = $dl
            FileSystem  = $fs
            CapacityGB  = $capGB
            FreeGB      = $freeGB
            FreePct     = $pct
            DirtyBitSet = $dirty
        })
    }
    return @($results)
}

# ============================================================================
# File      : tests/DiskCheck.Tests.ps1
# Requires  : Pester 5.3+, Windows PowerShell 5.1 or PowerShell 7.x
# Purpose   : Unit tests for components\*.ps1 of the Safe Disk Health Check.
#             Disks, volumes, chkdsk and fsutil are mocked (one read-only FSCTL query of the system drive runs on Windows): nothing is scanned.
# Run       : tests\Invoke-PesterTests.ps1
# ============================================================================

BeforeDiscovery {
    $script:OnWindows = ([Environment]::OSVersion.Platform -eq 'Win32NT')
}

BeforeAll {
    $root = Split-Path -Parent $PSScriptRoot
    $comp = Join-Path $root 'components'
    . (Join-Path $comp 'shared/Toolkit-SafeHelpers.ps1')
    foreach ($f in @('Check-PhysicalDisks.ps1', 'Check-StorageReliability.ps1', 'Check-VolumesDirtyBit.ps1',
                     'Check-StorageEvents.ps1', 'Invoke-OnlineChkdsk.ps1', 'Check-BitLockerStatus.ps1')) {
        . (Join-Path $comp $f)
    }
    function Write-ToolkitDebugOnly { param($Message) }
    function Get-CimInstance { param($ClassName, $Namespace, $Filter, $ErrorAction) }
    function Get-WinEvent { param($FilterHashtable, $MaxEvents, $ErrorAction) }
    function Get-ToolkitBitLockerState { param($MountPoint) }
    function Invoke-ToolkitProcessWithActivity { param($FilePath, $ArgumentList, $Label, [switch]$Quiet) }
    function New-TestVolume($Dirty, $Pct) { [pscustomobject]@{ DirtyBitSet = $Dirty; FreePct = $Pct } }
}

Describe 'Get-DiskHealthLevel' {
    It 'maps <Health> to <Level>' -TestCases @(
        @{ Health = 'Healthy'; Level = 'OK' }
        @{ Health = 'Warning'; Level = 'Warning' }
        @{ Health = 'Unknown'; Level = 'Warning' }
        @{ Health = 'Unhealthy'; Level = 'Critical' }
    ) { Get-DiskHealthLevel -HealthStatus $Health | Should -Be $Level }
}

Describe 'Get-DiskReliabilityLevel' {
    It 'returns <Level> for read <R>, write <W>, wear <Wear>, temperature <T>' -TestCases @(
        @{ R = 0; W = 0; Wear = 10; T = 40; Level = 'OK' }
        @{ R = 3; W = 0; Wear = 0; T = 40; Level = 'Critical' }
        @{ R = 0; W = 1; Wear = 0; T = 40; Level = 'Critical' }
        @{ R = 0; W = 0; Wear = 80; T = 40; Level = 'Warning' }
        @{ R = 0; W = 0; Wear = 0; T = 65; Level = 'Warning' }
        @{ R = 'N/A'; W = 'N/A'; Wear = 'N/A'; T = 'N/A'; Level = 'OK' }
    ) {
        Get-DiskReliabilityLevel -Reliability ([pscustomobject]@{ ReadErrors = $R; WriteErrors = $W; Wear = $Wear; Temperature = $T }) | Should -Be $Level
    }
}

Describe 'Get-VolumeHealthLevel' {
    It 'returns <Level> for dirty <Dirty> and free <Pct> percent' -TestCases @(
        @{ Dirty = $false; Pct = 50; Level = 'OK' }
        @{ Dirty = $true; Pct = 50; Level = 'Critical' }
        @{ Dirty = $false; Pct = 9.9; Level = 'Critical' }
        @{ Dirty = $false; Pct = 12; Level = 'Warning' }
        @{ Dirty = $null; Pct = 50; Level = 'Warning' }
        @{ Dirty = $null; Pct = $null; Level = 'Warning' }
        @{ Dirty = $false; Pct = 0; Level = 'Critical' }
    ) { Get-VolumeHealthLevel -Volume (New-TestVolume $Dirty $Pct) | Should -Be $Level }
}

Describe 'Get-FixedVolumeDirtySummary' {
    It 'reports a volume without capacity (locked BitLocker data drive) as "not readable", not 0 percent free' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = 'E:'; Capacity = $null; FreeSpace = $null; DirtyBitSet = $null; FileSystem = $null }) }
        Mock Get-VolumeDirtyBitNative { $null }
        Mock Get-FsutilDirtyState { $null }
        $v = @(Get-FixedVolumeDirtySummary)[0]
        $v.FreePct | Should -BeNullOrEmpty
        $v.DirtySource | Should -Be 'fsutil'
        Get-VolumeHealthLevel -Volume $v | Should -Be 'Warning'
    }
    It 'asks the file system (FSCTL) before fsutil text when WMI has no dirty bit' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = 'D:'; Capacity = [double]100GB; FreeSpace = [double]50GB; DirtyBitSet = $null; FileSystem = 'NTFS' }) }
        Mock Get-VolumeDirtyBitNative { $true }
        Mock Get-FsutilDirtyState { throw 'must not be called' }
        $v = @(Get-FixedVolumeDirtySummary)[0]
        $v.DirtyBitSet | Should -BeTrue
        $v.DirtySource | Should -Be 'FSCTL'
        Should -Invoke Get-FsutilDirtyState -Times 0 -Exactly
    }
    It 'computes free percent from bytes' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = 'C:'; Capacity = [double]100GB; FreeSpace = [double]25GB; DirtyBitSet = $false; FileSystem = 'NTFS' }) }
        $v = @(Get-FixedVolumeDirtySummary)[0]
        $v.FreePct | Should -Be 25
        $v.DirtySource | Should -Be 'Win32_Volume'
    }
    It 'skips volumes without a drive letter' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = $null; Capacity = 1GB; FreeSpace = 1GB; DirtyBitSet = $false; FileSystem = 'NTFS' }) }
        @(Get-FixedVolumeDirtySummary).Count | Should -Be 0
    }
}

Describe 'Get-VolumeDirtyBitNative' {
    It 'refuses anything that is not a drive letter' {
        Get-VolumeDirtyBitNative -DriveLetter '\\?\Volume{x}' | Should -BeNullOrEmpty
        Get-VolumeDirtyBitNative -DriveLetter 'CC:' | Should -BeNullOrEmpty
    }
    It 'returns $true, $false or $null for the system drive without throwing' -Skip:(-not $script:OnWindows) {
        $r = Get-VolumeDirtyBitNative -DriveLetter $env:SystemDrive
        ($null -eq $r -or $r -is [bool]) | Should -BeTrue
    }
}

Describe 'Get-FsutilDirtyState' {
    It 'reads "<Text>" as <Expected>' -TestCases @(
        @{ Text = 'Volume - C: is NOT Dirty'; Expected = $false }
        @{ Text = 'Volume - C: is Dirty'; Expected = $true }
        @{ Text = 'Volume C: is not dirty'; Expected = $false }
        @{ Text = 'Le volume C: n''est pas sale'; Expected = $null }
    ) {
        Mock Invoke-ToolkitNativeCommand { [pscustomobject]@{ ExitCode = 0; Output = @($Text) } }
        Get-FsutilDirtyState -DriveLetter 'C:' | Should -Be $Expected
    }
}

Describe 'Invoke-SafeOnlineChkdskScan' {
    It 'skips a non-NTFS system drive' {
        Mock Get-CimInstance { [pscustomobject]@{ FileSystem = 'ReFS' } }
        Mock Invoke-ToolkitProcessWithActivity { }
        $r = Invoke-SafeOnlineChkdskScan -DriveLetter 'C:'
        $r.Skipped | Should -BeTrue
        Should -Invoke Invoke-ToolkitProcessWithActivity -Times 0 -Exactly
    }
    It 'maps chkdsk exit <Code> to <Level>' -TestCases @(
        @{ Code = 0; Level = 'OK' }
        @{ Code = 1; Level = 'Warning' }
        @{ Code = 2; Level = 'Warning' }
        @{ Code = 3; Level = 'Critical' }
        @{ Code = 5; Level = 'Critical' }
    ) {
        Mock Get-CimInstance { [pscustomobject]@{ FileSystem = 'NTFS' } }
        Mock Invoke-ToolkitProcessWithActivity { [pscustomobject]@{ ExitCode = $Code; Output = @(); DurationText = '1s' } }
        $r = Invoke-SafeOnlineChkdskScan -DriveLetter 'C:'
        $r.Level | Should -Be $Level
        Should -Invoke Invoke-ToolkitProcessWithActivity -Times 1 -Exactly -ParameterFilter { (@($ArgumentList) -join ' ') -eq 'C: /scan' }
    }
}

Describe 'Get-RecentStorageIoEvents' {
    It 'queries each storage provider on its own so one failure cannot hide the others' {
        Mock Get-WinEvent { throw 'No events were found' } -ParameterFilter { $FilterHashtable.ProviderName -eq 'disk' }
        Mock Get-WinEvent { @([pscustomobject]@{ ProviderName = 'Ntfs'; Id = 55; TimeCreated = (Get-Date) }) } -ParameterFilter { $FilterHashtable.ProviderName -eq 'Ntfs' }
        Mock Get-WinEvent { } -ParameterFilter { $FilterHashtable.ProviderName -notin @('disk', 'Ntfs') }
        $ev = @(Get-RecentStorageIoEvents -Days 14)
        $ev.Count | Should -Be 1
        Should -Invoke Get-WinEvent -Times 7 -Exactly
    }
    It 'asks only for critical, error and warning events' {
        Mock Get-WinEvent { }
        $null = Get-RecentStorageIoEvents -Days 14
        Should -Invoke Get-WinEvent -ParameterFilter { (@($FilterHashtable.Level) -join ',') -eq '1,2,3' -and $FilterHashtable.LogName -eq 'System' }
    }
}

Describe 'Get-SystemDriveBitLockerSummary' {
    It 'describes a suspended volume and its restart count' {
        Mock Get-ToolkitBitLockerState { [pscustomobject]@{ Found = $true; Protection = 'Suspended'; ConversionStatus = 'FullyEncrypted'; EncryptionPercent = 100; SuspendCount = 2; Error = '' } }
        $t = Get-SystemDriveBitLockerSummary -MountPoint 'C:'
        $t | Should -Match 'protection suspended'
        $t | Should -Match 'resumes after 2 restart'
    }
    It 'says when the state is not available' {
        Mock Get-ToolkitBitLockerState { [pscustomobject]@{ Found = $false; Error = 'no WMI' } }
        Get-SystemDriveBitLockerSummary -MountPoint 'C:' | Should -Match 'not available'
    }
}

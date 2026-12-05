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
                     'Check-StorageEvents.ps1', 'Invoke-OnlineChkdsk.ps1', 'Check-BitLockerStatus.ps1',
                     'DiskHealth-Main.ps1')) {
        . (Join-Path $comp $f)
    }
    function Write-ToolkitDebugOnly { param($Message) $null = $Message }
    function Write-ToolkitLog { param($Message, $Color) $null = $Message; $null = $Color }
    function Set-ToolkitActivityStep {
        [CmdletBinding(SupportsShouldProcess = $true)]
        param($Step, $Label)
        $null = $PSCmdlet.ShouldProcess($Step, $Label)
    }
    function Get-ToolkitBitLockerState { param($MountPoint) $null = $MountPoint }
    function Invoke-ToolkitProcessWithActivity {
        param($FilePath, $ArgumentList, $Label, [switch]$Quiet)
        $null = $FilePath
        $null = $ArgumentList
        $null = $Label
        $null = $Quiet
    }
    function ConvertTo-TestVolume($Dirty, $Pct) { [pscustomobject]@{ DirtyBitSet = $Dirty; FreePct = $Pct } }
}

Describe 'Get-DcDiskHealthLevel' {
    It 'maps <Health> to <Level>' -TestCases @(
        @{ Health = 'Healthy'; Level = 'OK' }
        @{ Health = 'Warning'; Level = 'Warning' }
        @{ Health = 'Unknown'; Level = 'Warning' }
        @{ Health = 'Unhealthy'; Level = 'Critical' }
    ) { Get-DcDiskHealthLevel -HealthStatus $Health | Should -Be $Level }
}

Describe 'Get-DcDiskReliabilityLevel' {
    It 'returns <Level> for read <R>, write <W>, wear <Wear>, temperature <T>' -TestCases @(
        @{ R = 0; W = 0; Wear = 10; T = 40; Level = 'OK' }
        @{ R = 3; W = 0; Wear = 0; T = 40; Level = 'Critical' }
        @{ R = 0; W = 1; Wear = 0; T = 40; Level = 'Critical' }
        @{ R = 0; W = 0; Wear = 80; T = 40; Level = 'Warning' }
        @{ R = 0; W = 0; Wear = 0; T = 65; Level = 'Warning' }
        @{ R = 'N/A'; W = 'N/A'; Wear = 'N/A'; T = 'N/A'; Level = 'OK' }
    ) {
        Get-DcDiskReliabilityLevel -Reliability ([pscustomobject]@{ ReadErrors = $R; WriteErrors = $W; Wear = $Wear; Temperature = $T }) | Should -Be $Level
    }
}

Describe 'Get-DcVolumeHealthLevel' {
    It 'returns <Level> for dirty <Dirty> and free <Pct> percent' -TestCases @(
        @{ Dirty = $false; Pct = 50; Level = 'OK' }
        @{ Dirty = $true; Pct = 50; Level = 'Critical' }
        @{ Dirty = $false; Pct = 9.9; Level = 'Critical' }
        @{ Dirty = $false; Pct = 12; Level = 'Warning' }
        @{ Dirty = $null; Pct = 50; Level = 'Warning' }
        @{ Dirty = $null; Pct = $null; Level = 'Warning' }
        @{ Dirty = $false; Pct = 0; Level = 'Critical' }
    ) { Get-DcVolumeHealthLevel -Volume (ConvertTo-TestVolume $Dirty $Pct) | Should -Be $Level }
}

Describe 'Get-DcFixedVolumeDirtySummary' {
    It 'reports a volume without capacity (locked BitLocker data drive) as "not readable", not 0 percent free' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = 'E:'; Capacity = $null; FreeSpace = $null; DirtyBitSet = $null; FileSystem = $null }) }
        Mock Get-DcVolumeDirtyBitNative { $null }
        Mock Get-DcFsutilDirtyState { $null }
        $v = @(Get-DcFixedVolumeDirtySummary)[0]
        $v.FreePct | Should -BeNullOrEmpty
        $v.DirtySource | Should -Be 'fsutil'
        Get-DcVolumeHealthLevel -Volume $v | Should -Be 'Warning'
    }
    It 'asks the file system (FSCTL) before fsutil text when WMI has no dirty bit' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = 'D:'; Capacity = [double]100GB; FreeSpace = [double]50GB; DirtyBitSet = $null; FileSystem = 'NTFS' }) }
        Mock Get-DcVolumeDirtyBitNative { $true }
        Mock Get-DcFsutilDirtyState { throw 'must not be called' }
        $v = @(Get-DcFixedVolumeDirtySummary)[0]
        $v.DirtyBitSet | Should -BeTrue
        $v.DirtySource | Should -Be 'FSCTL'
        Should -Invoke Get-DcFsutilDirtyState -Times 0 -Exactly
    }
    It 'computes free percent from bytes' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = 'C:'; Capacity = [double]100GB; FreeSpace = [double]25GB; DirtyBitSet = $false; FileSystem = 'NTFS' }) }
        $v = @(Get-DcFixedVolumeDirtySummary)[0]
        $v.FreePct | Should -Be 25
        $v.DirtySource | Should -Be 'Win32_Volume'
    }
    It 'skips volumes without a drive letter' {
        Mock Get-CimInstance { @([pscustomobject]@{ DriveLetter = $null; Capacity = 1GB; FreeSpace = 1GB; DirtyBitSet = $false; FileSystem = 'NTFS' }) }
        @(Get-DcFixedVolumeDirtySummary).Count | Should -Be 0
    }
}

Describe 'Get-DcVolumeDirtyBitNative' {
    It 'refuses anything that is not a drive letter' {
        Get-DcVolumeDirtyBitNative -DriveLetter '\\?\Volume{x}' | Should -BeNullOrEmpty
        Get-DcVolumeDirtyBitNative -DriveLetter 'CC:' | Should -BeNullOrEmpty
    }
    It 'maps native query result <NativeResult> to <Expected>' -TestCases @(
        @{ NativeResult = 1; Expected = $true }
        @{ NativeResult = 0; Expected = $false }
        @{ NativeResult = -1; Expected = $null }
    ) {
        Mock Invoke-DcVolumeDirtyNativeQuery { $NativeResult }
        $result = Get-DcVolumeDirtyBitNative -DriveLetter 'C:'
        if ($null -eq $Expected) {
            $result | Should -BeNullOrEmpty
        } else {
            $result | Should -Be $Expected
        }
        Should -Invoke Invoke-DcVolumeDirtyNativeQuery -Times 1 -Exactly -ParameterFilter { $VolumePath -eq '\\.\C:' }
    }
}

Describe 'Get-DcFsutilDirtyState' {
    It 'reads "<Text>" as <Expected>' -TestCases @(
        @{ Text = 'Volume - C: is NOT Dirty'; Expected = $false }
        @{ Text = 'Volume - C: is Dirty'; Expected = $true }
        @{ Text = 'Volume C: is not dirty'; Expected = $false }
        @{ Text = 'Le volume C: n''est pas sale'; Expected = $null }
    ) {
        Mock Invoke-ToolkitNativeCommand { [pscustomobject]@{ ExitCode = 0; Output = @($Text) } }
        Get-DcFsutilDirtyState -DriveLetter 'C:' | Should -Be $Expected
    }
}

Describe 'Invoke-DcOnlineChkdskScan' {
    It 'skips a non-NTFS system drive' {
        Mock Get-CimInstance { [pscustomobject]@{ FileSystem = 'ReFS' } }
        Mock Invoke-ToolkitProcessWithActivity { }
        $r = Invoke-DcOnlineChkdskScan -DriveLetter 'C:'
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
        $r = Invoke-DcOnlineChkdskScan -DriveLetter 'C:'
        $r.Level | Should -Be $Level
        Should -Invoke Invoke-ToolkitProcessWithActivity -Times 1 -Exactly -ParameterFilter { (@($ArgumentList) -join ' ') -eq 'C: /scan' }
    }
}

Describe 'Get-DcRecentStorageIoEvents' {
    It 'queries each storage provider on its own so one failure cannot hide the others' {
        Mock Get-WinEvent { throw 'No events were found' } -ParameterFilter { $FilterHashtable.ProviderName -eq 'disk' }
        Mock Get-WinEvent { @([pscustomobject]@{ ProviderName = 'Ntfs'; Id = 55; TimeCreated = (Get-Date) }) } -ParameterFilter { $FilterHashtable.ProviderName -eq 'Ntfs' }
        Mock Get-WinEvent { } -ParameterFilter { $FilterHashtable.ProviderName -notin @('disk', 'Ntfs') }
        $ev = @(Get-DcRecentStorageIoEvents -Days 14)
        $ev.Count | Should -Be 1
        Should -Invoke Get-WinEvent -Times 7 -Exactly
    }
    It 'asks only for critical, error and warning events' {
        Mock Get-WinEvent { }
        $null = Get-DcRecentStorageIoEvents -Days 14
        Should -Invoke Get-WinEvent -ParameterFilter { (@($FilterHashtable.Level) -join ',') -eq '1,2,3' -and $FilterHashtable.LogName -eq 'System' }
    }
}

Describe 'Get-DcSystemDriveBitLockerSummary' {
    It 'describes a suspended volume and its restart count' {
        Mock Get-ToolkitBitLockerState { [pscustomobject]@{ Found = $true; Protection = 'Suspended'; ConversionStatus = 'FullyEncrypted'; EncryptionPercent = 100; SuspendCount = 2; Error = '' } }
        $t = Get-DcSystemDriveBitLockerSummary -MountPoint 'C:'
        $t | Should -Match 'protection suspended'
        $t | Should -Match 'resumes after 2 restart'
    }
    It 'says when the state is not available' {
        Mock Get-ToolkitBitLockerState { [pscustomobject]@{ Found = $false; Error = 'no WMI' } }
        Get-DcSystemDriveBitLockerSummary -MountPoint 'C:' | Should -Match 'not available'
    }
}

Describe 'Invoke-DcChecks (host entry)' {
    BeforeEach {
        Mock Get-DcPhysicalDiskSummary { @([pscustomobject]@{ DeviceId = 0; FriendlyName = 'Disk'; MediaType = 'SSD'; BusType = 'NVMe'; Size = 512GB; HealthStatus = 'Healthy'; OperationalStatus = @('OK') }) }
        Mock Get-DcDiskReliabilitySummary { [pscustomobject]@{ Supported = $false } }
        Mock Get-DcFixedVolumeDirtySummary { @() }
        Mock Get-DcSystemDriveBitLockerSummary { 'BitLocker: off' }
        Mock Get-DcRecentStorageIoEvents { @() }
        Mock Invoke-DcOnlineChkdskScan { [pscustomobject]@{ Skipped = $false; Level = 'OK'; ExitCode = 0; Meaning = 'no errors'; Duration = '1 s'; FileSystem = 'NTFS' } }
    }
    It 'returns a result object with exit code 0 when everything is healthy' {
        $r = Invoke-DcChecks
        $r.Tool | Should -Be 'DiskCheck'
        $r.Result | Should -Be 'Completed'
        $r.ExitCode | Should -Be 0
        $r.Critical | Should -Be 0
    }
    It 'returns exit code 2 for an unhealthy disk without exiting the session' {
        Mock Get-DcPhysicalDiskSummary { @([pscustomobject]@{ DeviceId = 0; FriendlyName = 'Disk'; MediaType = 'HDD'; BusType = 'SATA'; Size = 1TB; HealthStatus = 'Unhealthy'; OperationalStatus = @('Degraded') }) }
        $r = Invoke-DcChecks
        $r.ExitCode | Should -Be 2
        $r.Critical | Should -BeGreaterThan 0
    }
}

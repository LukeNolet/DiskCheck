Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-SystemDriveBitLockerSummary {
    param([string]$MountPoint = $env:SystemDrive)
    $mp = $MountPoint.Trim().TrimEnd('\')
    if ($mp -match '^[A-Za-z]$') { $mp = $mp + ':' }

    # Primary: locale-independent Win32_EncryptableVolume CIM query
    try {
        $vol = Get-CimInstance -Namespace 'root\CIMV2\Security\MicrosoftVolumeEncryption' -ClassName Win32_EncryptableVolume -Filter ("DriveLetter='" + $mp + "'") -ErrorAction Stop
        if ($null -ne $vol) {
            $protCode = [int](Get-SafeProp $vol 'ProtectionStatus' 2)
            $convCode = -1
            $pctEnc   = $null
            try {
                $convRes  = Invoke-CimMethod -InputObject $vol -MethodName GetConversionStatus -ErrorAction Stop
                $convCode = [int](Get-SafeProp $convRes 'ConversionStatus' -1)
                $pctEnc   = Get-SafeProp $convRes 'EncryptionPercentage' $null
            } catch {}

            $protText = switch ($protCode) {
                0 { 'Protection Off' }
                1 { 'Protection On' }
                default { 'Protection Unknown' }
            }
            $convText = switch ($convCode) {
                0 { 'Fully Decrypted' }
                1 { 'Fully Encrypted' }
                2 { 'Encryption In Progress' }
                3 { 'Decryption In Progress' }
                4 { 'Encryption Paused' }
                5 { 'Decryption Paused' }
                default { 'Status Unknown' }
            }
            $pctDisp        = if ($null -ne $pctEnc) { ([string]$pctEnc) + '%' } else { 'N/A' }
            $needsAttention = (($convCode -in @(1, 2, 4, 5)) -and ($protCode -eq 0)) -or ($convCode -in @(4, 5))
            $warnSuffix     = if ($needsAttention) { ' [WARN: Encrypted volume protection suspended or paused]' } else { '' }
            $summary        = $mp + ' ' + $protText + ' | ' + $convText + ' (' + $pctDisp + ')' + $warnSuffix

            return [PSCustomObject]@{
                MountPoint          = $mp
                ProtectionOn        = ($protCode -eq 1)
                NeedsAttention      = $needsAttention
                PercentageEncrypted = $pctEnc
                Source              = 'CIM'
                Summary             = $summary
            }
        }
    } catch {
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('Win32_EncryptableVolume CIM fallback to manage-bde: ' + $_.Exception.Message)
        }
    }

    # Fallback: manage-bde.exe -status (guarded against ErrorActionPreference=Stop)
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $bdeLines = @(& "$env:SystemRoot\System32\manage-bde.exe" -status $mp 2>&1)
        $bdeRc    = $LASTEXITCODE
        if ($bdeRc -ne 0) {
            if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
                Write-ToolkitDebug -Level 'DEBUG' ('manage-bde -status exited ' + $bdeRc + ': ' + ($bdeLines -join ' '))
            }
            return [PSCustomObject]@{
                MountPoint          = $mp
                ProtectionOn        = $false
                NeedsAttention      = $false
                PercentageEncrypted = $null
                Source              = 'manage-bde'
                Summary             = ($mp + ' BitLocker status unavailable (ExitCode=' + $bdeRc + ').')
            }
        }
        $prot = ($bdeLines | Where-Object { [string]$_ -match 'Protection Status:' } | Select-Object -First 1)
        $pctE = ($bdeLines | Where-Object { [string]$_ -match 'Percentage Encrypted:' } | Select-Object -First 1)
        $pStr = if ($prot) { ([string]$prot).Trim() } else { 'Status unavailable (localized output)' }
        $eStr = if ($pctE) { ' | ' + ([string]$pctE).Trim() } else { '' }
        $isOn = ($pStr -match 'Protection On')
        $isSuspended = ($pStr -match 'Protection Off') -and ($eStr -match '[1-9]\d*%')
        return [PSCustomObject]@{
            MountPoint          = $mp
            ProtectionOn        = $isOn
            NeedsAttention      = $isSuspended
            PercentageEncrypted = $null
            Source              = 'manage-bde'
            Summary             = ($mp + ' ' + $pStr + $eStr)
        }
    } catch {
        return [PSCustomObject]@{
            MountPoint          = $mp
            ProtectionOn        = $false
            NeedsAttention      = $false
            PercentageEncrypted = $null
            Source              = 'Unavailable'
            Summary             = 'manage-bde.exe unavailable.'
        }
    } finally {
        $ErrorActionPreference = $prevEap
    }
}
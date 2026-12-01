# ============================================================================
# Component : Check-BitLockerStatus
# Version   : 3.0.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-SafeHelpers.ps1, Toolkit-Log.ps1
# Purpose   : BitLocker / device encryption state of one volume, read from the
#             Win32_EncryptableVolume class (works in every display language).
#             Falls back to "manage-bde -status" text when WMI is unavailable.
#             Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-SystemDriveBitLockerSummary {
    param([string]$MountPoint = $env:SystemDrive)
    $conv = @{ 0 = 'fully decrypted'; 1 = 'fully encrypted'; 2 = 'encryption in progress'; 3 = 'decryption in progress'; 4 = 'encryption paused'; 5 = 'decryption paused' }
    try {
        $vol = Get-CimInstance -Namespace 'root\cimv2\Security\MicrosoftVolumeEncryption' -ClassName Win32_EncryptableVolume -Filter ("DriveLetter='" + $MountPoint + "'") -ErrorAction Stop
        if ($null -ne $vol) {
            $prot = [int](Get-ToolkitSafeProperty -InputObject $vol -PropertyName 'ProtectionStatus' -DefaultValue 2)
            $protText = switch ($prot) { 0 { 'protection off' } 1 { 'protection on' } default { 'protection unknown (volume locked)' } }
            $pctText = ''
            try {
                $cs = Invoke-CimMethod -InputObject $vol -MethodName GetConversionStatus -ErrorAction Stop
                if ([int]$cs.ReturnValue -eq 0) {
                    $state = [int]$cs.ConversionStatus
                    $label = if ($conv.ContainsKey($state)) { $conv[$state] } else { 'state ' + $state }
                    $pctText = ', ' + $label + ', ' + $cs.EncryptionPercentage + ' percent encrypted'
                }
            } catch {}
            return ($MountPoint + ' BitLocker ' + $protText + $pctText)
        }
    } catch {
        Write-ToolkitDebugOnly ('[DEBUG] Win32_EncryptableVolume unavailable: ' + $_.Exception.Message)
    }
    # Fallback: manage-bde text (English labels only; other languages show the raw lines)
    try {
        $res = Invoke-ToolkitNativeCommand -FilePath (Join-Path ([Environment]::SystemDirectory) 'manage-bde.exe') -Arguments @('-status', $MountPoint)
        $lines = @($res.Output | Where-Object { $_ -match 'Protection Status|Percentage Encrypted' } | ForEach-Object { ([string]$_).Trim() })
        if ($lines.Count -gt 0) { return ($MountPoint + ' ' + ($lines -join ' | ')) }
        return ($MountPoint + ' BitLocker status not available (manage-bde exit ' + $res.ExitCode + ')')
    } catch {
        return ($MountPoint + ' BitLocker status not available')
    }
}

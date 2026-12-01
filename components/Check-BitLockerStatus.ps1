# ============================================================================
# Component : Check-BitLockerStatus
# Version   : 3.4.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-BitLockerStatus.ps1 (Get-ToolkitBitLockerState)
# Purpose   : One readable line about BitLocker / device encryption on a volume
#             for the report. The state comes from the shared, read-only
#             Get-ToolkitBitLockerState (Win32_EncryptableVolume first, then
#             Get-BitLockerVolume), so every toolkit gives the same answer and
#             no translated manage-bde text is parsed. Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcSystemDriveBitLockerSummary {
    param([string]$MountPoint = $env:SystemDrive)
    $b = Get-ToolkitBitLockerState -MountPoint $MountPoint
    if (-not $b.Found) {
        $why = ''
        if (-not [string]::IsNullOrEmpty([string]$b.Error)) { $why = ' (' + [string]$b.Error + ')' }
        Write-ToolkitDebugOnly ('[DEBUG] BitLocker state not available for ' + $MountPoint + $why)
        return ($MountPoint + ' BitLocker status not available' + $why)
    }
    $protText = switch ([string]$b.Protection) {
        'On'        { 'protection on' }
        'Off'       { 'protection off' }
        'Suspended' { 'protection suspended' }
        default     { 'protection unknown (volume locked?)' }
    }
    $text = $MountPoint + ' BitLocker ' + $protText + ', ' + [string]$b.ConversionStatus
    if ([int]$b.EncryptionPercent -ge 0) { $text += ', ' + [int]$b.EncryptionPercent + ' percent encrypted' }
    if ([int]$b.SuspendCount -gt 0) { $text += ', resumes after ' + [int]$b.SuspendCount + ' restart(s)' }
    return $text
}

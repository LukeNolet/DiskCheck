Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-RecentStorageIoEvents {
    param([int]$Days = 14)
    $windowMs = [int64]$Days * 24 * 60 * 60 * 1000
    # Filter server-side in Event Log engine by Provider, Level (Critical/Error/Warning),
    # storage/WHEA EventIDs, and time window BEFORE MaxEvents so noisy System events
    # (Kernel-General 1, WindowsUpdateClient 19) cannot crowd out real disk errors.
    $xpath = @"
<QueryList>
  <Query Id="0" Path="System">
    <Select Path="System">
      *[System[
        Provider[
          @Name='disk' or
          @Name='Ntfs' or
          @Name='Microsoft-Windows-Ntfs' or
          @Name='stornvme' or
          @Name='storahci' or
          @Name='volsnap' or
          @Name='Microsoft-Windows-WHEA-Logger'
        ]
        and (Level=1 or Level=2 or Level=3)
        and (
          EventID=1 or EventID=7 or EventID=11 or EventID=17 or EventID=18 or
          EventID=19 or EventID=20 or EventID=36 or EventID=51 or EventID=55 or
          EventID=98 or EventID=129 or EventID=130 or EventID=140 or EventID=153 or EventID=157
        )
        and TimeCreated[timediff(@SystemTime) &lt;= $windowMs]
      ]]
    </Select>
  </Query>
</QueryList>
"@
    try {
        [object[]]$ioEvs = @(Get-WinEvent -FilterXml $xpath -MaxEvents 250 -ErrorAction Stop)
        return [PSCustomObject]@{
            Events     = $ioEvs
            QueryError = ''
        }
    } catch {
        $fqid = [string]$_.FullyQualifiedErrorId
        if ($fqid -match 'NoMatchingEventsFound' -or $_.Exception.Message -match 'No events were found') {
            return [PSCustomObject]@{
                Events     = @()
                QueryError = ''
            }
        }
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'WARN' ('Get-WinEvent storage query failed: ' + $_.Exception.Message)
        }
        return [PSCustomObject]@{
            Events     = @()
            QueryError = $_.Exception.Message
        }
    }
}
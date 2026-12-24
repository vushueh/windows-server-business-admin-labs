# Read-only effective-state capture for a Q031 test computer. Runs elevated or as SYSTEM.
# Writes to stdout. The only side effects: a temporary user-rights export (deleted) and one
# harmless child process used to see whether process-creation auditing logs it.
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
function H($t) { "`r`n### $t" }

H time; (Get-Date).ToUniversalTime().ToString('o')
H identity
$cs = Get-CimInstance Win32_ComputerSystem; $os = Get-CimInstance Win32_OperatingSystem
"name=$($cs.Name) domain=$($cs.Domain) joined=$($cs.PartOfDomain) os=$($os.Caption) build=$($os.BuildNumber)"
H secureChannel; "$(Test-ComputerSecureChannel)"
H gpresult; gpresult /scope computer /r
H audit; auditpol /get /category:* /r | ConvertFrom-Csv | Where-Object { $_.'Inclusion Setting' -ne 'No Auditing' } | Sort-Object Subcategory | ForEach-Object { "$($_.Subcategory)=$($_.'Inclusion Setting')" }
H processEvent
$since = Get-Date
Start-Process -FilePath "$env:SystemRoot\System32\whoami.exe" -Wait -WindowStyle Hidden
Start-Sleep 5
"event4688_whoami=$(@(Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4688; StartTime=$since} -ErrorAction SilentlyContinue | Where-Object { $_.Message -match 'whoami\.exe' }).Count)"
H firewall
Get-NetFirewallProfile -PolicyStore ActiveStore | ForEach-Object { "$($_.Name) enabled=$($_.Enabled) in=$($_.DefaultInboundAction) out=$($_.DefaultOutboundAction) localRules=$($_.AllowLocalFirewallRules) logBlocked=$($_.LogBlocked) logKB=$($_.LogMaxSizeKilobytes)" }
H firewallLog
$log = "$env:SystemRoot\System32\LogFiles\Firewall\pfirewall.log"
if (Test-Path $log) { "dropLines4444=$(@(Select-String -Path $log -Pattern ' DROP TCP \S+ \S+ \d+ 4444 ').Count)" } else { 'dropLines4444=no log file' }
H registry
$p = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
"InactivityTimeoutSecs=$($p.InactivityTimeoutSecs)"
"legalnoticecaption=$($p.legalnoticecaption)"
"legalnoticetext=$($p.legalnoticetext)"
"SCENoApplyLegacyAuditPolicy=$((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa').SCENoApplyLegacyAuditPolicy)"
H localAdministrators
([ADSI]'WinNT://./Administrators,group').psbase.Invoke('Members') | ForEach-Object { ([ADSI]$_).InvokeGet('AdsPath') }
H userRights
$f = Join-Path $env:windir 'Temp\p05-rights.inf'
$null = secedit /export /areas USER_RIGHTS /cfg $f
Get-Content $f | Where-Object { $_ -match '^SeDeny(Remote)?InteractiveLogonRight' }
'(no line above for a right means nobody holds it)'
Remove-Item $f -Force

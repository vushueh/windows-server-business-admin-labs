<# NEEDS APPROVAL per share. Copies one old folder into one new share. The original is never changed or deleted.
   A file that already exists in the new share is never overwritten; the check reports it if it differs.
   Old permissions are NOT copied: files take the new folder's permissions. Default only lists what would be copied. #>
param([Parameter(Mandatory)][string]$From,[Parameter(Mandatory)][ValidateSet('Finance','HR','IT','Management','Sales','Shared','Archives')][string]$To,[switch]$Apply)
$ErrorActionPreference='Stop'
if($env:COMPUTERNAME -ne 'WIN-FS01'){ throw 'Run this on WIN-FS01.' }
$dest="D:\Shares\$To"; if(!(Test-Path $From) -or !(Test-Path $dest)){ throw 'A folder is missing.' }
$From=(Get-Item -LiteralPath $From -Force).FullName.TrimEnd('\'); $dest=(Get-Item -LiteralPath $dest -Force).FullName.TrimEnd('\')
$ic=[StringComparison]::OrdinalIgnoreCase
if("$From\".StartsWith("$dest\",$ic) -or "$dest\".StartsWith("$From\",$ic)){ throw 'One folder is inside the other.' }
if((Split-Path $From -Leaf) -match '^(SYSVOL|NETLOGON|ADMIN\$|[A-Z]\$)$'){ throw 'That is a system share.' }
$log="$env:ProgramData\P06\copy-$To-$(Get-Date -f yyyyMMdd-HHmmss).log"
$a=@($From,$dest,'/E','/COPY:DAT','/DCOPY:DAT','/XJ','/XO','/XN','/XC','/R:2','/W:2','/NP',"/LOG:$log"); if(!$Apply){ $a+='/L' }
& robocopy @a | Out-Null; $c=$LASTEXITCODE; "robocopy code $c, log $log"
if($c -ge 8){ throw 'Some files failed.' }
if($Apply){ $bad=0; gci -LiteralPath $From -Recurse -File -Force -Attributes !ReparsePoint | % { $d=Join-Path $dest $_.FullName.Substring($From.Length+1)
  if(!(Test-Path -LiteralPath $d) -or (Get-FileHash -LiteralPath $_.FullName).Hash -ne (Get-FileHash -LiteralPath $d).Hash){ $bad++; "DIFFERENT $($_.FullName)" } }
  if($bad){ throw "$bad files do not match" }; 'every file matches' }

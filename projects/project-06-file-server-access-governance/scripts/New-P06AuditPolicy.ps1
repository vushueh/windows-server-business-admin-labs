<# NEEDS APPROVAL. Makes a NEW policy that records file changes, for WIN-FS01 only. Never edits an existing policy.
   -Step Create : makes the policy, not linked. Set the audit subcategory by hand (printed below).
   -Step Link   : limits it to WIN-FS01, then links it to the Servers OU. #>
param([ValidateSet('Create','Link')][string]$Step='Create',[string]$Id,[switch]$Apply)
$ErrorActionPreference='Stop'; Import-Module GroupPolicy,ActiveDirectory
$n='P06-SRV-FileAudit'; $ou='OU=Servers,OU=ManagedComputers,DC=Chongong,DC=local'; $tag=if($Apply){'APPLY'}else{'PLAN'}
$gpo=Get-GPO -Name $n -ea SilentlyContinue
if($Step -eq 'Create'){
  if($gpo){ throw "$n already exists." }
  "[$tag] create $n, not linked"; if($Apply){ New-GPO -Name $n -Comment 'Q032: file change auditing on WIN-FS01' | ft DisplayName,Id }
  'Then in Group Policy Management, edit it: Computer Configuration > Policies > Windows Settings > Security Settings >'
  'Advanced Audit Policy Configuration > Audit Policies > Object Access > Audit File System = Success and Failure'
}else{
  if(!$gpo){ throw "$n does not exist." }
  $csv="\\$((Get-ADDomain).DNSRoot)\SYSVOL\$((Get-ADDomain).DNSRoot)\Policies\{$($gpo.Id)}\Machine\Microsoft\Windows NT\Audit\audit.csv"
  $rows=@(Import-Csv $csv)
  if($rows.Count -ne 1 -or $rows[0].'Subcategory GUID' -ne '{0cce921d-69ae-11d9-bed3-505054503030}' -or $rows[0].'Setting Value' -ne '3'){ throw 'The policy must hold exactly one setting: File System, Success and Failure.' }
  Get-ADComputer 'WIN-FS01' | Out-Null
  if("$($gpo.Id)" -ne $Id){ throw 'Give -Id with the id printed when the policy was created.' }
  "[$tag] only WIN-FS01 may apply $n; link it last to $ou"
  if($Apply){
    Set-GPPermission -Guid $gpo.Id -TargetName 'WIN-FS01' -TargetType Computer -PermissionLevel GpoApply | Out-Null
    Set-GPPermission -Guid $gpo.Id -TargetName 'Authenticated Users' -TargetType Group -PermissionLevel GpoRead -Replace -Confirm:$false | Out-Null
    $who=@(Get-GPPermission -Guid $gpo.Id -All | ? Permission -eq 'GpoApply')
    if($who.Count -ne 1 -or $who[0].Trustee.Name -notin 'WIN-FS01','WIN-FS01$'){ throw 'Someone else could still receive this policy. Not linked.' }
    New-GPLink -Guid $gpo.Id -Target $ou -LinkEnabled Yes | Out-Null }
}

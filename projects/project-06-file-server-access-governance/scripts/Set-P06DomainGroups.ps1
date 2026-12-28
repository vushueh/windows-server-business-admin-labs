<# NEEDS APPROVAL. Adds the two missing pieces of the group design. Default is a plan; nothing is ever removed.
   1. Creates DL-Finance-Share-RO (empty). 2. Puts GG-IT-Admins into DL-IT-Share-Full. #>
param([switch]$Apply)
$ErrorActionPreference='Stop'; Import-Module ActiveDirectory
if((Get-ADDomain).DistinguishedName -ne 'DC=Chongong,DC=local'){ throw 'Unexpected domain.' }
$tag=if($Apply){'APPLY'}else{'PLAN'}; $ou='OU=DomainLocalGroups,OU=Groups,DC=Chongong,DC=local'
Get-ADOrganizationalUnit $ou | Out-Null
$it=Get-ADGroup 'GG-IT-Admins'; if($it.GroupScope -ne 'Global' -or $it.GroupCategory -ne 'Security'){ throw 'GG-IT-Admins is not a global security group.' }
$map=Get-Content "$PSScriptRoot\access-map.json" -Raw | ConvertFrom-Json
$names=@($map.shares.grants.group | ? {$_} | select -Unique)
# Check everything before the first change.
foreach($g in $names){
  $x=Get-ADGroup -Filter "SamAccountName -eq '$g'"
  if($x){ if($x.GroupScope -ne 'DomainLocal' -or $x.GroupCategory -ne 'Security'){ throw "$g is not a domain local security group." } }
  elseif($g -ne 'DL-Finance-Share-RO'){ throw "$g should already exist from Project 02." }
}
foreach($g in $names){ if(Get-ADGroup -Filter "SamAccountName -eq '$g'"){ "[ok] $g"; continue }
  "[$tag] create $g"
  if($Apply){ New-ADGroup -Name $g -SamAccountName $g -GroupScope DomainLocal -GroupCategory Security -Path $ou -Description 'P06 read-only access to the Finance share' } }
if((Get-ADGroupMember 'DL-IT-Share-Full').SamAccountName -contains 'GG-IT-Admins'){ '[ok] GG-IT-Admins is in DL-IT-Share-Full' }
else{ "[$tag] add GG-IT-Admins to DL-IT-Share-Full"; if($Apply){ Add-ADGroupMember 'DL-IT-Share-Full' $it } }

<#
Runs on the Hyper-V host. Makes only NEW files and NEW virtual machines, never connected to a real network.
  -Step Base : unpacks Windows Server 2022 evaluation into a disk that has never been started
  -Step Seal : adds the file server features and marks the disk read-only
  -Step Vm   : makes one virtual machine from a copy of that disk (WIN-FS01 or Q032-TEST)
No password is stored. Windows asks for the administrator password and licence terms at the console.
#>
param([Parameter(Mandatory)][ValidateSet('Base','Seal','Vm')][string]$Step,
      [ValidateSet('WIN-FS01','Q032-TEST')][string]$Name,
      [string]$Iso='D:\Hyper-V\ISOs\SERVER_EVAL_x64FRE_en-us.iso',
      [string]$Root='D:\Hyper-V\Q032',[string]$Source='D:\Hyper-V\Q032\scripts')
$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$base="$Root\base\ws2022-eval-never-started.vhdx"
if((Get-Volume -DriveLetter D).SizeRemaining -lt 250GB){ throw 'Less than 250 GB free on D.' }
if($Step -eq 'Base'){
  if(Test-Path $base){ throw "$base already exists" }
  New-Item (Split-Path $base) -ItemType Directory -Force | Out-Null
  $tmp="$base.building.vhdx"; $isoIn=$false; $vhdIn=$false
  try{
    New-VHD $tmp -SizeBytes 80GB -Dynamic | Out-Null
    $dk=Mount-VHD $tmp -NoDriveLetter -Passthru | Get-Disk; $vhdIn=$true; $n=$dk.Number
    if($dk.Location -ne $tmp -or $dk.Size -ne 80GB -or $dk.PartitionStyle -ne 'RAW' -or $dk.IsBoot -or $dk.IsSystem){ throw 'This is not the new empty disk.' }
    Initialize-Disk $n -PartitionStyle GPT
    $msr='{e3c9e316-0b5c-4db8-817d-f92df00215ae}'; $auto=@(Get-Partition -DiskNumber $n -ea SilentlyContinue)
    if($auto | ? GptType -ne $msr){ throw 'Unexpected partition.' }
    $auto | Remove-Partition -Confirm:$false
    $efi=New-Partition -DiskNumber $n -Size 260MB -GptType '{ebd0a0a2-b9e5-4433-87c0-68b6b72699c7}'
    New-Partition -DiskNumber $n -Size 16MB -GptType $msr | Out-Null
    $os=New-Partition -DiskNumber $n -UseMaximumSize
    $efi | Format-Volume -FileSystem FAT32 -NewFileSystemLabel System -Confirm:$false | Out-Null
    $os | Format-Volume -FileSystem NTFS -NewFileSystemLabel Windows -Confirm:$false | Out-Null
    $free=@([char[]](80..89) | ? { !(Test-Path "${_}:\") -and !(Get-Volume -DriveLetter $_ -ea SilentlyContinue) }); $me="$($free[0]):"; $mo="$($free[1]):"
    $efi | Add-PartitionAccessPath -AccessPath $me; $os | Add-PartitionAccessPath -AccessPath $mo
    Mount-DiskImage $Iso -Access ReadOnly | Out-Null; $isoIn=$true
    $l=(Get-DiskImage $Iso | Get-Volume).DriveLetter
    Expand-WindowsImage -ImagePath "${l}:\sources\install.wim" -Index 2 -ApplyPath "$mo\" | Out-Null
    & "$env:SystemRoot\System32\bcdboot.exe" "$mo\Windows" /s $me /f UEFI; if($LASTEXITCODE){ throw 'bcdboot failed' }
    # Take the letters away first: Windows drops the letter by itself once this is a system partition.
    $efi | Remove-PartitionAccessPath -AccessPath $me; $os | Remove-PartitionAccessPath -AccessPath $mo
    $efi | Set-Partition -GptType '{c12a7328-f81f-11d2-ba4b-00a0c93ec93b}'
  } finally { if($isoIn){ Dismount-DiskImage $Iso | Out-Null }; if($vhdIn){ Dismount-VHD $tmp } }
  return
}
if($Step -eq 'Seal'){
  if(Test-Path $base){ throw "$base already exists" }
  $tmp="$base.building.vhdx"; if((Get-VHD $tmp).Attached){ throw 'The new disk is still in use.' }
  $r=Install-WindowsFeature -Vhd $tmp -Name FS-FileServer,FS-Resource-Manager,RSAT-FSRM-Mgmt,Windows-Server-Backup
  if(!$r.Success){ throw "Features failed: $($r.ExitCode)" }
  # Windows can hold the file for a moment after adding features.
  for($i=0;;$i++){ try{ Move-Item $tmp $base; break }catch{ if($i -ge 12){ throw }; Start-Sleep 5 } }
  Set-ItemProperty $base IsReadOnly $true; 'base ready'; return
}
if(!$Name){ throw 'Give -Name' }
if(Get-VM | ? Name -eq $Name){ throw "$Name already exists" }
if(!(Test-Path $base)){ throw 'Run -Step Base and -Step Seal first.' }
$dir="$Root\$Name"; if(Test-Path $dir){ throw "$dir already exists" }
if((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB -lt 12){ throw 'Less than 12 GB memory free.' }
New-Item $dir -ItemType Directory | Out-Null
$disk="$dir\$Name-os.vhdx"; Copy-Item $base $disk; Set-ItemProperty $disk IsReadOnly $false
$mo="$dir\mount"; New-Item $mo -ItemType Directory | Out-Null
$part=Mount-VHD $disk -NoDriveLetter -Passthru | Get-Disk | Get-Partition | sort Size | select -Last 1
try{
  $part | Add-PartitionAccessPath -AccessPath $mo
  New-Item "$mo\Q032","$mo\Windows\Panther" -ItemType Directory -Force | Out-Null
  $files='access-map.json','Set-P06FileServer.ps1','Start-P06Guest.ps1','Install-FirstStart.cmd'; if($Name -eq 'Q032-TEST'){ $files+='Test-P06Isolated.ps1' }
  foreach($f in $files){ Copy-Item "$Source\$f" "$mo\Q032\$f" }
  (Get-Content "$Source\unattend.xml" -Raw).Replace('__NAME__',$Name) | Set-Content "$mo\Windows\Panther\unattend.xml" -Encoding UTF8
  $part | Remove-PartitionAccessPath -AccessPath $mo
} finally { Dismount-VHD $disk }
New-VHD "$dir\$Name-data.vhdx" -SizeBytes 200GB -Dynamic | Out-Null
$vm=New-VM -Name $Name -Generation 2 -MemoryStartupBytes 4GB -VHDPath $disk -Path $Root
$vm | Set-VM -ProcessorCount 2 -StaticMemory -AutomaticCheckpointsEnabled $false -CheckpointType Production -AutomaticStartAction Nothing -AutomaticStopAction ShutDown -Notes 'Q032 file server project. Not connected to any network.'
$vm | Set-VMFirmware -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows
Add-VMHardDiskDrive -VM $vm -Path "$dir\$Name-data.vhdx"
if($Name -eq 'Q032-TEST'){ New-VHD "$dir\$Name-backup.vhdx" -SizeBytes 40GB -Dynamic | Out-Null; Add-VMHardDiskDrive -VM $vm -Path "$dir\$Name-backup.vhdx" }
Get-VMNetworkAdapter -VM $vm | Remove-VMNetworkAdapter
if(Get-VMNetworkAdapter -VM $vm){ throw 'The new machine still has a network card. Not starting it.' }
if($Name -eq 'Q032-TEST'){ # an empty private switch: no host, no other machine, no real network
  if(!(Get-VMSwitch -Name 'Q032-Private' -ea SilentlyContinue)){ New-VMSwitch -Name 'Q032-Private' -SwitchType Private | Out-Null }
  Add-VMNetworkAdapter -VM $vm -SwitchName 'Q032-Private' }
Start-VM -VM $vm; Get-VM -Id $vm.Id | fl Name,Id,State,ProcessorCount,MemoryStartup

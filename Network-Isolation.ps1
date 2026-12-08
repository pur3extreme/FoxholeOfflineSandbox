#Requires -Version 5.1
[CmdletBinding()]
param([ValidateSet('Enable','Disable','Check')][string]$Mode='Enable',[string]$OfflineRoot='')
$ErrorActionPreference='Stop'
$config=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'SandboxConfig.json') -Raw | ConvertFrom-Json
# The launcher passes the client folder it is about to start; default to the config.
$copyRoot=if($OfflineRoot){$OfflineRoot}else{$config.OfflineRoot}
if(-not $copyRoot){$copyRoot='OfflineClient'}
if(-not [IO.Path]::IsPathRooted($copyRoot)){$copyRoot=Join-Path $PSScriptRoot $copyRoot}
$copyRoot=[IO.Path]::GetFullPath($copyRoot).TrimEnd('\')
$marker=Join-Path $copyRoot '.foxhole-offline-explorer'
if(-not(Test-Path -LiteralPath $marker)){throw 'Prepare the sandbox copy with Launch-Offline.cmd before configuring its firewall rules.'}
$steamRoot=(Get-Content -LiteralPath $marker -Raw).Trim().TrimEnd('\')
if($copyRoot -eq $steamRoot -or $copyRoot.StartsWith($steamRoot+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Refusing firewall changes: sandbox overlaps the Steam installation.'}
$paths=@((Join-Path $copyRoot 'War.exe'),(Join-Path $copyRoot 'War\Binaries\Win64\War-Win64-Shipping.exe'))
$hash=[Security.Cryptography.SHA256]::Create()
try{$id=([BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($copyRoot.ToLowerInvariant())))).Replace('-','').Substring(0,12)}finally{$hash.Dispose()}
$rules=@()
for($i=0;$i -lt $paths.Count;$i++){
 foreach($direction in @('Inbound','Outbound')){
  $rules += [pscustomobject]@{Name="FoxholeSandbox-$id-$i-$direction";Program=$paths[$i];Direction=$direction}
 }
}
function Test-Isolation {
 if((Get-Service -Name MpsSvc).Status -ne 'Running'){return $false}
 # The COM read interface is available to ordinary users. ActiveStore CIM reads
 # require elevation on some Windows installations, even when rules already exist.
 $policy=New-Object -ComObject HNetCfg.FwPolicy2
 foreach($profile in @(1,2,4)){if(-not $policy.FirewallEnabled($profile)){return $false}}
 if($policy.LocalPolicyModifyState -ne 0){return $false}
 $available=@($policy.Rules | Where-Object {$_.Grouping -eq 'Foxhole Offline Sandbox'})
 foreach($spec in $rules){
  $direction=if($spec.Direction -eq 'Inbound'){1}else{2}
  $found=@($available | Where-Object {
   $_.ApplicationName.Replace('\\','\') -eq $spec.Program -and $_.Direction -eq $direction -and
   $_.Enabled -and $_.Action -eq 0 -and $_.Profiles -eq 2147483647 -and $_.Protocol -eq 256 -and
   $_.LocalAddresses -eq '*' -and $_.RemoteAddresses -eq '*'
  })
  if($found.Count -eq 0){return $false}
 }
 return $true
}
if($Mode -eq 'Check'){Test-Isolation;return}
$identity=[Security.Principal.WindowsIdentity]::GetCurrent()
$principal=New-Object Security.Principal.WindowsPrincipal($identity)
if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){
 # Elevate this helper only; never run the game as administrator.
 $helper=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
 $arguments='-NoLogo -NoProfile -ExecutionPolicy Bypass -File "'+$PSCommandPath+'" -Mode '+$Mode+' -OfflineRoot "'+$copyRoot+'"'
 try{
  $child=Start-Process -FilePath $helper -ArgumentList $arguments -Verb RunAs -WindowStyle Hidden -PassThru -Wait
  if($child.ExitCode -ne 0){throw "Firewall helper exited with code $($child.ExitCode). See Network-Isolation.log."}
 }catch{throw ('Windows administrator approval is needed to change firewall rules. '+$_.Exception.Message)}
 return
}
$log=Join-Path $PSScriptRoot 'Network-Isolation.log'
try{
 foreach($spec in $rules){
  if($Mode -eq 'Disable'){
   Get-NetFirewallRule -Name $spec.Name -ErrorAction SilentlyContinue | Remove-NetFirewallRule
  }else{
   if(-not(Test-Path -LiteralPath $spec.Program)){throw ('Sandbox executable is missing: '+$spec.Program)}
   $existing=Get-NetFirewallRule -Name $spec.Name -ErrorAction SilentlyContinue
   if($existing){$existing | Remove-NetFirewallRule}
   New-NetFirewallRule -Name $spec.Name -DisplayName ('Foxhole Offline Sandbox '+$spec.Direction+' - '+[IO.Path]::GetFileName($spec.Program)) -Group 'Foxhole Offline Sandbox' -Direction $spec.Direction -Action Block -Enabled True -Profile Any -Program $spec.Program -Protocol Any | Out-Null
  }
 }
 if($Mode -eq 'Enable' -and -not(Test-Isolation)){throw 'Effective firewall isolation could not be confirmed. Check Windows Firewall and organization policy.'}
 $message="$(Get-Date -Format o) $Mode completed for $copyRoot. Steam and the installed game were not changed."
 Add-Content -LiteralPath $log -Value $message
 Write-Host $message
}catch{
 Add-Content -LiteralPath $log -Value ("$(Get-Date -Format o) FAILED: "+$_.Exception.Message)
 throw
}

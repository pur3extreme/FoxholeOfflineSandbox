$ErrorActionPreference='Stop'
$project=Split-Path $PSScriptRoot -Parent
. (Join-Path $project 'Launcher-Support.ps1')
$testRoot=Join-Path ([IO.Path]::GetTempPath()) ('Foxhole Package Test '+[guid]::NewGuid())
New-Item -ItemType Directory -Path $testRoot | Out-Null
function Assert($condition,$message){if(-not $condition){throw $message}}
$game=Join-Path $testRoot 'Steam library\steamapps\common\Foxhole'
$exe=Join-Path $game 'War\Binaries\Win64\War-Win64-Shipping.exe'
New-Item -ItemType Directory -Path (Split-Path $exe) -Force | Out-Null
$bytes=New-Object byte[] 512
[BitConverter]::GetBytes([int]128).CopyTo($bytes,0x3c)
[BitConverter]::GetBytes([int]0x4550).CopyTo($bytes,128)
[BitConverter]::GetBytes([uint32]0x6ad65302).CopyTo($bytes,136)
[BitConverter]::GetBytes([uint32]0x5013000).CopyTo($bytes,208)
[IO.File]::WriteAllBytes($exe,$bytes)
$fixtureHash = (Microsoft.PowerShell.Utility\Get-FileHash -LiteralPath $exe).Hash
function Get-FileHash {
    param($LiteralPath,$Algorithm)
    $result = Microsoft.PowerShell.Utility\Get-FileHash -LiteralPath $LiteralPath -Algorithm $Algorithm
    if ($result.Hash -eq $fixtureHash) { $result.Hash='6CC174C5BC26242E4AD191871E35A67D9BAAD603E5AB88512F8701AA6CAE81E3' }
    return $result
}
Assert-SupportedFoxhole $exe
$bytes[136]=0;[IO.File]::WriteAllBytes($exe,$bytes)
$rejected=$false;try{Assert-SupportedFoxhole $exe}catch{$rejected=$true};Assert $rejected 'Wrong executable was accepted'
[BitConverter]::GetBytes([uint32]0x6ad65302).CopyTo($bytes,136);[IO.File]::WriteAllBytes($exe,$bytes)
$steam=Join-Path $testRoot 'Steam'
New-Item -ItemType Directory -Path (Join-Path $steam 'steamapps') -Force | Out-Null
$library=Join-Path $testRoot 'Steam library'
Set-Content (Join-Path $steam 'steamapps\libraryfolders.vdf') ('"libraryfolders" { "1" { "path" "'+$library.Replace('\','\\')+'" } }')
Assert (@(Get-SteamLibraries @($steam)) -contains $library) 'Secondary library not discovered'
$package=Join-Path $testRoot 'Extracted Sandbox'
New-Item -ItemType Directory -Path $package | Out-Null
foreach($name in @('Sandbox-Launcher.ps1','Launcher-Support.ps1','maps.json','SandboxConfig.json')){Copy-Item (Join-Path $project $name) $package}
foreach($part in @('runtime\UE4SS_v3.0.1','runtime\VC-Runtime','Mods\FoxholeOfflineExplorer')){New-Item -ItemType Directory -Path (Join-Path $package $part) -Force | Out-Null}
foreach($name in @('UE4SS.dll','dwmapi.dll','UE4SS-settings.ini')){Set-Content (Join-Path $package ('runtime\UE4SS_v3.0.1\'+$name)) 'test fixture'}
Copy-Item (Join-Path $project 'runtime\UE4SS_v3.0.1\UE4SS-settings.ini') (Join-Path $package 'runtime\UE4SS_v3.0.1\UE4SS-settings.ini') -Force
Set-Content (Join-Path $package 'runtime\VC-Runtime\vcruntime140.dll') 'test fixture'
Set-Content (Join-Path $package 'Mods\FoxholeOfflineExplorer\fixture.txt') 'test fixture'
Add-Content (Join-Path $package 'Launcher-Support.ps1') 'function Find-Foxhole { return $global:autoGame }'
Add-Content (Join-Path $package 'Launcher-Support.ps1') 'function Select-FoxholeFolder { $global:prompted=$true;return $global:fixtureGame }'
Set-Content (Join-Path $package 'Network-Isolation.ps1') 'param([string]$Mode) return $true'
$global:fixtureGame=$game;$global:autoGame=$game;$global:prompted=$false
function Get-Process { return $null }
function robocopy { $global:copyCount++;$global:copiedFrom=$args[0];$global:copiedTo=$args[1];New-Item -ItemType Directory -Path (Join-Path $args[1] 'War\Binaries\Win64') -Force | Out-Null;Copy-Item -LiteralPath (Join-Path $args[0] 'War\Binaries\Win64\War-Win64-Shipping.exe') -Destination (Join-Path $args[1] 'War\Binaries\Win64');$global:LASTEXITCODE=0 }
function Start-Sleep {}
function Start-Process {
 param($FilePath,$WorkingDirectory,$ArgumentList,[switch]$PassThru)
 $global:launchCount=1+$global:launchCount;$global:launchArguments=$ArgumentList;$global:launchRegion=$env:FOXHOLE_STARTING_REGION;$global:launchFaction=$env:FOXHOLE_FACTION
 $p=[pscustomobject]@{Id=123;HasExited=$false};$p | Add-Member ScriptMethod Refresh {};return $p
}
$config=Get-Content (Join-Path $package 'SandboxConfig.json') -Raw | ConvertFrom-Json
$config.StartingRegion='AcrithiaHex';$config.Faction='Warden'
$config | ConvertTo-Json | Set-Content (Join-Path $package 'SandboxConfig.json')
& (Join-Path $package 'Sandbox-Launcher.ps1')
Assert ($global:copiedFrom -eq $game -and -not $global:prompted) 'Automatic discovery was not used'
Assert ($global:copiedTo -eq (Join-Path $package 'OfflineClient')) 'Copy is not relative to extracted package'
Assert ($global:launchRegion -eq '/Game/Maps/Master/AcrithiaHex' -and $global:launchFaction -eq 'Warden') 'Configuration did not reach game environment'
Assert (-not $global:launchArguments.Contains('-ExecCmds')) 'Unexpected graphics console overrides'
$installedSettings = Get-Content (Join-Path $global:copiedTo 'War\Binaries\Win64\UE4SS-settings.ini') -Raw
Assert ($installedSettings -match '(?m)^bUseUObjectArrayCache = false') 'UE4SS object array caching was not disabled'
Assert ($global:launchArguments.Contains('/Game/Maps/Master/AcrithiaHex?')) 'Starting map not passed to executable'
Assert (-not $env:FOXHOLE_FACTION -and -not $env:FOXHOLE_STARTING_REGION) 'Launch environment leaked'
$bytes[136]=0;[IO.File]::WriteAllBytes($exe,$bytes)
& (Join-Path $package 'Sandbox-Launcher.ps1')
Assert ($global:copyCount -eq 1 -and $global:launchCount -eq 2) 'Steam update overwrote the pinned copy or prevented launch'
$rejected=$false;try{& (Join-Path $package 'Sandbox-Launcher.ps1') -OfflineRoot 'WrongVersion' -PrepareOnly}catch{$rejected=$_.Exception.Message -like '*Foxhole version mismatch*'}
Assert ($rejected -and -not (Test-Path (Join-Path $package 'WrongVersion'))) 'Mismatch did not stop first install before writing'
[BitConverter]::GetBytes([uint32]0x6ad65302).CopyTo($bytes,136);[IO.File]::WriteAllBytes($exe,$bytes)
$global:autoGame=$null
& (Join-Path $package 'Sandbox-Launcher.ps1') -OfflineRoot 'FallbackClient' -PrepareOnly
Assert $global:prompted 'Missing installation did not use folder fallback'
$before=$global:launchCount
Set-Content (Join-Path $package 'Network-Isolation.ps1') 'param([string]$Mode) return $false'
$rejected=$false;try{& (Join-Path $package 'Sandbox-Launcher.ps1')}catch{$rejected=$true}
Assert ($rejected -and $global:launchCount -eq $before) 'Launcher started despite failed firewall verification'
$nestedPackage=Join-Path $game 'Mods\Nested Sandbox'
New-Item -ItemType Directory -Path $nestedPackage -Force | Out-Null
foreach($name in @('Sandbox-Launcher.ps1','Launcher-Support.ps1')){Copy-Item (Join-Path $package $name) $nestedPackage}
$rejected=$false
try{& (Join-Path $nestedPackage 'Sandbox-Launcher.ps1') -PrepareOnly}catch{$rejected=$_.Exception.Message -like '*Move the entire sandbox folder outside*'}
Assert ($rejected -and -not (Test-Path (Join-Path $nestedPackage 'OfflineClient'))) 'Nested sandbox was not stopped before setup'
$config.Faction='invalid';$config | ConvertTo-Json | Set-Content (Join-Path $package 'SandboxConfig.json')
$rejected=$false;try{& (Join-Path $package 'Sandbox-Launcher.ps1') -PrepareOnly}catch{$rejected=$true};Assert $rejected 'Invalid faction accepted'
Write-Host 'PASS: Steam libraries, version refusal, paths with spaces, config handoff, folder fallback and environment cleanup.'

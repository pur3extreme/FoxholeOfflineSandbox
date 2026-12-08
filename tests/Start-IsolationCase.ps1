#Requires -Version 5.1
[CmdletBinding()]
param([ValidateSet('NoUE4SS','UE4SSNoMods','UE4SSMinimal')][string]$Variant = 'NoUE4SS')
$ErrorActionPreference = 'Stop'
$package = Split-Path $PSScriptRoot -Parent
$root = 'E:\Foxhole\OfflineClient'
$bin = Join-Path $root 'War\Binaries\Win64'
$exe = Join-Path $bin 'War-Win64-Shipping.exe'
if (Get-Process 'War-Win64-Shipping','War' -ErrorAction SilentlyContinue) { throw 'Close Foxhole before running an isolation case.' }
$case = Join-Path $package ('diagnostics\isolation-' + $Variant)
New-Item -ItemType Directory -Path $case -Force | Out-Null
$proxy = Join-Path $bin 'dwmapi.dll'
$disabled = Join-Path $bin 'dwmapi.dll.isolation-disabled'
if (Test-Path -LiteralPath $disabled) { Move-Item -LiteralPath $disabled -Destination $proxy -Force }
# Copy the user's engine settings to an isolated override file; normal settings
# and the Steam installation are not modified by the test.
$normalIni = Join-Path $root 'OfflineUser\Saved\Config\WindowsNoEditor\Engine.ini'
$engineIni = Join-Path $case 'Engine.ini'
$original = Get-Content -LiteralPath $normalIni -Raw
$original + @'

[/Script/EngineSettings.GameMapsSettings]
GameDefaultMap=/Game/Maps/Master/DeadlandsHex
GlobalDefaultGameMode=/Script/War.SimGameMode
LocalMapOptions=?game=/Script/War.SimGameMode
'@ | Set-Content -LiteralPath $engineIni
$settingsPath = Join-Path $bin 'UE4SS-settings.ini'
$backup = Join-Path $package 'diagnostics\isolation-original-UE4SS-settings.ini'
if (-not (Test-Path -LiteralPath $backup)) { Copy-Item -LiteralPath $settingsPath -Destination $backup }
Copy-Item -LiteralPath $backup -Destination $settingsPath -Force
if ($Variant -eq 'NoUE4SS') {
    Move-Item -LiteralPath $proxy -Destination $disabled
} else {
    $emptyMods = Join-Path $case 'EmptyMods'
    New-Item -ItemType Directory -Path $emptyMods -Force | Out-Null
    if ($Variant -eq 'UE4SSMinimal') {
        $scriptDirectory = Join-Path $emptyMods 'NativeIsolation\Scripts'
        New-Item -ItemType Directory -Path $scriptDirectory -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'native-minimal.lua') -Destination (Join-Path $scriptDirectory 'main.lua') -Force
        Set-Content -LiteralPath (Join-Path $emptyMods 'mods.txt') -Value 'NativeIsolation : 1'
        New-Item -ItemType File -Path (Join-Path $emptyMods 'NativeIsolation\enabled.txt') -Force | Out-Null
    }
    $settings = Get-Content -LiteralPath $settingsPath -Raw
    $settings = $settings -replace '(?m)^ModsFolderPath\s*=.*$', ('ModsFolderPath = ' + $emptyMods.Replace('\','/'))
    Set-Content -LiteralPath $settingsPath -Value $settings
    if ($Variant -eq 'UE4SSMinimal') {
        # UE4SS 3.0.1 resolves Lua startup from its original Mods root even when
        # the override is logged. Use that known-working layout for this case.
        Copy-Item -LiteralPath $backup -Destination $settingsPath -Force
        $normalMods = Join-Path $bin 'Mods'
        $modsBackup = Join-Path $package 'diagnostics\isolation-original-mods.txt'
        if (-not (Test-Path -LiteralPath $modsBackup)) { Copy-Item -LiteralPath (Join-Path $normalMods 'mods.txt') -Destination $modsBackup }
        Copy-Item -LiteralPath (Join-Path $emptyMods 'NativeIsolation') -Destination $normalMods -Recurse -Force
        Set-Content -LiteralPath (Join-Path $normalMods 'mods.txt') -Value 'NativeIsolation : 1'
    }
}
# No mod authorization or automatic Lua probe in either variant.
Remove-Item Env:\FOXHOLE_OFFLINE_EXPLORER,Env:\FOXHOLE_EXPLORER_TEST -ErrorAction SilentlyContinue
$userDir = Join-Path $case 'User'
$mapOverride = '-ini:Engine:[/Script/EngineSettings.GameMapsSettings]:GameDefaultMap=/Game/Maps/Master/DeadlandsHex,GlobalDefaultGameMode=/Script/War.SimGameMode,LocalMapOptions=?game=/Script/War.SimGameMode'
$defaultEngine = Join-Path $package 'diagnostics\isolation-NoUE4SS\DefaultEngine.ini'
$argsLine = "-game -log -windowed -ResX=1280 -ResY=720 -dx11 -SaveToUserDir -UserDir=`"$userDir`""
if ($Variant -ne 'UE4SSMinimal') { $argsLine += " -EngineINI=`"$engineIni`" -DefEngineINI=`"$defaultEngine`" $mapOverride" }
$process = Start-Process -FilePath $exe -WorkingDirectory $bin -ArgumentList $argsLine -PassThru
[pscustomobject]@{Variant=$Variant; ProcessId=$process.Id; Started=(Get-Date).ToString('o'); Arguments=$argsLine; ProxyDisabled=($Variant -eq 'NoUE4SS')} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $case 'case.json')
Write-Output "Started $Variant case as process $($process.Id). Logs: $case"

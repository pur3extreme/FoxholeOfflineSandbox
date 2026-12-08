#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$package = Split-Path $PSScriptRoot -Parent
$bin = 'E:\Foxhole\OfflineClient\War\Binaries\Win64'
if (Get-Process 'War-Win64-Shipping','War' -ErrorAction SilentlyContinue) {
    throw 'Close the test client before restoring the normal explorer.'
}
$disabledProxy = Join-Path $bin 'dwmapi.dll.isolation-disabled'
if (Test-Path -LiteralPath $disabledProxy) {
    Move-Item -LiteralPath $disabledProxy -Destination (Join-Path $bin 'dwmapi.dll') -Force
}
$settingsBackup = Join-Path $package 'diagnostics\isolation-original-UE4SS-settings.ini'
if (Test-Path -LiteralPath $settingsBackup) {
    Copy-Item -LiteralPath $settingsBackup -Destination (Join-Path $bin 'UE4SS-settings.ini') -Force
}
$modsBackup = Join-Path $package 'diagnostics\isolation-original-mods.txt'
if (Test-Path -LiteralPath $modsBackup) {
    Copy-Item -LiteralPath $modsBackup -Destination (Join-Path $bin 'Mods\mods.txt') -Force
}
$enabled = Join-Path $bin 'Mods\NativeIsolation\enabled.txt'
if (Test-Path -LiteralPath $enabled) {
    Move-Item -LiteralPath $enabled -Destination ($enabled + '.disabled') -Force
}
$temporaryPak = 'E:\Foxhole\OfflineClient\War\Content\Paks\zz_OfflineIsolation_P.pak'
if (Test-Path -LiteralPath $temporaryPak) {
    Move-Item -LiteralPath $temporaryPak -Destination (Join-Path $package 'diagnostics\isolation-NoUE4SS\zz_OfflineIsolation_P.pak') -Force
}
Write-Output 'Normal explorer configuration restored.'

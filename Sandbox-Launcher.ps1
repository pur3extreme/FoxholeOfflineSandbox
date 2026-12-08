#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$GameRoot = '',
    [string]$OfflineRoot = '',
    [string]$Map = '',
    [switch]$PrepareOnly,
    # Keep the existing offline copy even when Steam has a newer supported build.
    [switch]$SkipClientUpdate,
    # Report whether the offline copy would be updated from Steam, then stop.
    [switch]$CheckClientUpdate,
    [switch]$NativeBuildTest = $true
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Launcher-Support.ps1')
# An extracted sandbox can be several folders below the game root.
$parent = Get-Item -LiteralPath $PSScriptRoot
while ($parent) {
    if (Test-FoxholeRoot $parent.FullName) {
        throw "The sandbox is inside the Foxhole installation at '$($parent.FullName)'. Move the entire sandbox folder outside the Foxhole installation and run Launch-Offline.cmd again."
    }
    $parent = $parent.Parent
}
$config = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'SandboxConfig.json') -Raw | ConvertFrom-Json
$env:FOXHOLE_SANDBOX_CONFIG = Join-Path $PSScriptRoot 'SandboxConfig.json'
$catalog = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'maps.json') -Raw | ConvertFrom-Json
if ($config.Faction -notin @('Colonial','Warden')) { throw 'SandboxConfig.json Faction must be Colonial or Warden.' }
$config.Faction = if ($config.Faction -ieq 'Warden') { 'Warden' } else { 'Colonial' }
if (-not $Map) {
    $region = @($catalog | Where-Object { $_.name -eq $config.StartingRegion -or $_.path -eq $config.StartingRegion })
    if ($region.Count -ne 1) { throw 'StartingRegion must match a name or path in maps.json.' }
    $Map = $region[0].path
}
if ($Map -notin $catalog.path) { throw 'Map must be a local path from maps.json.' }
if (-not $OfflineRoot) { $OfflineRoot = $config.OfflineRoot }
if (-not $OfflineRoot) { $OfflineRoot = 'OfflineClient' }
if (-not [IO.Path]::IsPathRooted($OfflineRoot)) { $OfflineRoot = Join-Path $PSScriptRoot $OfflineRoot }
$targetRoot = [IO.Path]::GetFullPath($OfflineRoot).TrimEnd('\')
$relativeExe = 'War\Binaries\Win64\War-Win64-Shipping.exe'
$targetExe = Join-Path $targetRoot $relativeExe
$marker = Join-Path $targetRoot '.foxhole-offline-explorer'
$pending = Join-Path $targetRoot '.foxhole-copy-in-progress'
$hasCopy = (-not (Test-Path -LiteralPath $pending)) -and (Test-Path -LiteralPath $marker -PathType Leaf) -and (Test-Path -LiteralPath $targetExe -PathType Leaf)
function Test-NestedRoots([string]$a, [string]$b) {
    return $a -eq $b -or $a.StartsWith($b + '\', [StringComparison]::OrdinalIgnoreCase) -or $b.StartsWith($a + '\', [StringComparison]::OrdinalIgnoreCase)
}
$updateFrom = $null
if ($hasCopy) {
    # Replace the offline copy in place when Steam has a different build that the
    # mod supports. An unsupported Steam build never touches the offline copy. The
    # copy itself may be an older build the mod no longer supports: it is updated.
    if (-not $SkipClientUpdate) {
        $steamRoot = if ($GameRoot) { $GameRoot } elseif ($config.GameRoot) { $config.GameRoot } else { Find-Foxhole }
        if (Test-FoxholeRoot $steamRoot) {
            $steamRoot = [IO.Path]::GetFullPath($steamRoot).TrimEnd('\')
            if (Test-NestedRoots $targetRoot $steamRoot) { throw 'GameRoot and OfflineRoot must be separate, non-nested directories.' }
            $steamBuild = Get-FoxholeBuild (Join-Path $steamRoot $relativeExe)
            $copyBuild = Get-FoxholeBuild $targetExe
            $copyLabel = if ($copyBuild.Label) { $copyBuild.Label } else { "an unsupported build (SHA-256 $($copyBuild.Hash))" }
            if ($steamBuild.Hash -eq $copyBuild.Hash) {
                Write-Host "The offline copy matches Steam ($($copyBuild.Label))."
            } elseif ($steamBuild.Label) {
                $updateFrom = $steamRoot
                Write-Host "Steam has $($steamBuild.Label); the offline copy has $copyLabel. The offline copy will be updated from $steamRoot."
            } else {
                Write-Host "Steam Foxhole (SHA-256 $($steamBuild.Hash)) is not supported by this mod yet. Keeping the offline copy ($copyLabel)."
            }
        } else {
            Write-Host 'Steam Foxhole was not found; keeping the offline copy.'
        }
    }
    if ($CheckClientUpdate) { if ($updateFrom) { Write-Host 'Client update: would update.' } else { Write-Host 'Client update: none.' }; return }
    if (-not $updateFrom) { Assert-SupportedFoxhole $targetExe }
    if (-not $updateFrom) { Write-Host "Using the existing Foxhole copy at $targetRoot. Steam files will not be copied." }
} else {
    if (-not $GameRoot) { $GameRoot = $config.GameRoot }
    if (-not $GameRoot) { $GameRoot = Find-Foxhole }
    if (-not (Test-FoxholeRoot $GameRoot)) { $GameRoot = Select-FoxholeFolder }
    if (-not (Test-FoxholeRoot $GameRoot)) { throw 'The selected folder does not contain Foxhole. Select the folder containing War.' }
    $sourceRoot = [IO.Path]::GetFullPath($GameRoot).TrimEnd('\')
    if ($targetRoot -eq $sourceRoot -or $targetRoot.StartsWith($sourceRoot + '\', [StringComparison]::OrdinalIgnoreCase) -or $sourceRoot.StartsWith($targetRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'GameRoot and OfflineRoot must be separate, non-nested directories.'
    }
    Assert-SupportedFoxhole (Join-Path $sourceRoot $relativeExe)
    if ($CheckClientUpdate) { Write-Host 'Client update: no complete offline copy; a full copy would be made.'; return }
}
if (Get-Process -Name 'War-Win64-Shipping','War' -ErrorAction SilentlyContinue) { throw 'Close Foxhole before preparing or launching the offline copy.' }
if ($updateFrom) {
    # Mirror the Steam build over the offline copy. OfflineUser (settings, saves)
    # and the marker files are kept; UE4SS, the mod and the sandbox paks are
    # reinstalled below. An interrupted update leaves the pending marker, so the
    # next run resumes it through the normal copy path.
    Set-Content -LiteralPath $pending -Value $updateFrom
    Write-Host 'Updating the offline Foxhole copy from Steam. Wait for the copy summary.'
    & robocopy $updateFrom $targetRoot /MIR /COPY:DAT /DCOPY:DAT /R:1 /W:1 /ETA /NDL /XD Saved Mods ue4ss OfflineUser /XF dwmapi.dll UE4SS.dll UE4SS-settings.ini .foxhole-offline-explorer .foxhole-copy-in-progress
    if ($LASTEXITCODE -ge 8) { throw "Client update failed (robocopy $LASTEXITCODE). Run the launcher again to resume." }
    if ((Get-FoxholeBuild $targetExe).Hash -ne (Get-FoxholeBuild (Join-Path $updateFrom $relativeExe)).Hash) { throw 'Client update did not produce the Steam executable. Run the launcher again to resume.' }
    Assert-SupportedFoxhole $targetExe
    Set-Content -LiteralPath $marker -Value $updateFrom
    Remove-Item -LiteralPath $pending
}
$runtime = Join-Path $PSScriptRoot 'runtime\UE4SS_v3.0.1'
if (-not (Test-Path -LiteralPath (Join-Path $runtime 'UE4SS.dll'))) { throw 'Bundled UE4SS runtime is missing.' }
if (-not $hasCopy) {
    New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null
    $copySourceMarker = if (Test-Path -LiteralPath $pending) { $pending } else { $marker }
    if (Test-Path -LiteralPath $copySourceMarker) {
        if ((Get-Content -LiteralPath $copySourceMarker -Raw).Trim() -ne $sourceRoot) { throw 'Offline copy was created from a different GameRoot.' }
    } elseif (Get-ChildItem -LiteralPath $targetRoot -Force) {
        throw 'OfflineRoot must be empty on first use.'
    }
    Set-Content -LiteralPath $pending -Value $sourceRoot
    Write-Host 'Copying the supported Foxhole build. Wait for the copy summary.'
    # /MIR so a resumed client update also drops files the new build removed;
    # the folder is otherwise empty or a partial copy of the same source.
    & robocopy $sourceRoot $targetRoot /MIR /COPY:DAT /DCOPY:DAT /R:1 /W:1 /ETA /NDL /XD Saved Mods ue4ss OfflineUser /XF dwmapi.dll UE4SS.dll UE4SS-settings.ini .foxhole-offline-explorer .foxhole-copy-in-progress
    if ($LASTEXITCODE -ge 8) { throw "Game copy failed (robocopy $LASTEXITCODE)." }
    Assert-SupportedFoxhole $targetExe
    Set-Content -LiteralPath $marker -Value $sourceRoot
    Remove-Item -LiteralPath $pending
}
Write-Host 'Installing UE4SS and the exploration mod...'
$bin = Join-Path $targetRoot 'War\Binaries\Win64'
# Steam's documented development launch file keeps RestartAppIfNecessary from
# redirecting this copied executable to the normal Steam installation.
Set-Content -LiteralPath (Join-Path $bin 'steam_appid.txt') -Value '505460' -Encoding Ascii
Copy-Item -LiteralPath (Join-Path $runtime 'UE4SS.dll'),(Join-Path $runtime 'dwmapi.dll') -Destination $bin -Force
$settings = Get-Content -LiteralPath (Join-Path $runtime 'UE4SS-settings.ini') -Raw
$guiEnabled = if ($config.UE4SSDebugGui -eq $false) { 0 } else { 1 }
$settings = $settings -replace '(?m)^GuiConsoleEnabled\s*=.*$', "GuiConsoleEnabled = $guiEnabled"
Write-Host "UE4SS graphical debugger enabled: $guiEnabled"
$settings = $settings -replace '(?m)^GraphicsAPI\s*=.*$', 'GraphicsAPI = dx11'
Set-Content -LiteralPath (Join-Path $bin 'UE4SS-settings.ini') -Value $settings
Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'runtime\VC-Runtime') -Filter '*.dll' -File | Copy-Item -Destination $bin -Force
$mods = Join-Path $bin 'Mods'
New-Item -ItemType Directory -Path $mods -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Mods\FoxholeOfflineExplorer') -Destination $mods -Recurse -Force
Set-Content -LiteralPath (Join-Path $mods 'mods.txt') -Value 'FoxholeOfflineExplorer : 1'
# Small offline-only asset overrides, including the sandbox loading artwork.
$pakSource = Join-Path $PSScriptRoot 'Paks'
if (Test-Path -LiteralPath $pakSource) {
    $pakTarget = Join-Path $targetRoot 'War\Content\Paks'
    New-Item -ItemType Directory -Path $pakTarget -Force | Out-Null
    Get-ChildItem -LiteralPath $pakSource -Filter '*.pak' -File | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $pakTarget -Force
    }
}
if ($PrepareOnly) { Write-Host "Offline copy prepared at $targetRoot"; return }
# Firewall approval applies only to the helper, never the game process.
if ($config.RequireNetworkIsolation -ne $false) {
    $networkHelper = Join-Path $PSScriptRoot 'Network-Isolation.ps1'
    if (-not (& $networkHelper -Mode Check -OfflineRoot $targetRoot)) {
        Write-Host 'Blocking network access for the sandbox copy. Windows will request administrator approval once.'
        & $networkHelper -Mode Enable -OfflineRoot $targetRoot
    }
    if (-not (& $networkHelper -Mode Check -OfflineRoot $targetRoot)) { throw 'Sandbox network isolation is not active; refusing to launch.' }
}

$env:FOXHOLE_STARTING_REGION = $Map
$env:FOXHOLE_FACTION = $config.Faction
$env:FOXHOLE_OFFLINE_EXPLORER = '1'
if ($NativeBuildTest) { $env:FOXHOLE_EXPLORER_TEST = 'native' }
try {
    Write-Host "Starting the local map: $Map"
    $process = Start-Process -FilePath (Join-Path $targetRoot $relativeExe) -WorkingDirectory $bin -ArgumentList "$Map`?game=/Script/Engine.GameModeBase -game -log -windowed -ResX=1600 -ResY=900 -dx11 -SaveToUserDir -UserDir=`"$targetRoot\OfflineUser`"" -PassThru
    Write-Host "Explorer process $($process.Id). F5 selects maps, F6 loads, F7 recovers the view. Native mode: B builds, F2 toggles cameras, Ctrl+S saves, Ctrl+O loads."
    Start-Sleep -Seconds 8
    $process.Refresh()
    if ($process.HasExited) {
        throw "Copied client exited during startup (code $($process.ExitCode)). Check $bin\UE4SS.log and $targetRoot\OfflineUser\Saved\Logs\War.log."
    }
} finally {
    Remove-Item Env:\FOXHOLE_STARTING_REGION,Env:\FOXHOLE_FACTION -ErrorAction SilentlyContinue
    Remove-Item Env:\FOXHOLE_OFFLINE_EXPLORER -ErrorAction SilentlyContinue
    Remove-Item Env:\FOXHOLE_EXPLORER_TEST -ErrorAction SilentlyContinue
}



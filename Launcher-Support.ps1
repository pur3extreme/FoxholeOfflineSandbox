function Test-FoxholeRoot([string]$Path) {
    return $Path -and (Test-Path -LiteralPath (Join-Path $Path 'War\Binaries\Win64\War-Win64-Shipping.exe'))
}
function Get-SteamLibraries([string[]]$SteamRoots) {
    $all = @($SteamRoots)
    foreach ($steam in $SteamRoots) {
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            $content = Get-Content -LiteralPath $vdf -Raw
            foreach ($match in [regex]::Matches($content, '"(?:path|\d+)"\s+"([^"]+)"')) {
                $path = $match.Groups[1].Value.Replace('\\','\')
                if ([IO.Path]::IsPathRooted($path)) { $all += $path }
            }
        }
    }
    return $all | Where-Object { $_ } | Select-Object -Unique
}
function Find-Foxhole {
    $roots = @()
    foreach ($key in @('HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam')) {
        $entry = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        if ($entry.SteamPath) { $roots += $entry.SteamPath }
        if ($entry.InstallPath) { $roots += $entry.InstallPath }
    }
    if (${env:ProgramFiles(x86)}) { $roots += Join-Path ${env:ProgramFiles(x86)} 'Steam' }
    foreach ($library in @(Get-SteamLibraries $roots)) {
        $manifest = Join-Path $library 'steamapps\appmanifest_505460.acf'
        $install = 'Foxhole'
        if (Test-Path -LiteralPath $manifest) {
            $match = [regex]::Match((Get-Content -LiteralPath $manifest -Raw),'"installdir"\s+"([^"]+)"')
            if ($match.Success) { $install = $match.Groups[1].Value }
        }
        $candidate = Join-Path $library ('steamapps\common\' + $install)
        if (Test-FoxholeRoot $candidate) { return [IO.Path]::GetFullPath($candidate) }
    }
}
function Select-FoxholeFolder {
    Write-Host 'Foxhole was not found automatically. Select the installed Foxhole folder (containing War).'
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $dialog.Description = 'Select your installed Foxhole folder (steamapps\common\Foxhole)'
        $dialog.ShowNewFolderButton = $false
        try {
            if ($dialog.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { throw 'Folder selection cancelled.' }
            return $dialog.SelectedPath
        } finally { $dialog.Dispose() }
    } catch {
        if ($_.Exception.Message -eq 'Folder selection cancelled.') { throw }
        return (Read-Host 'Enter the full Foxhole installation folder').Trim('"')
    }
}
function Get-FoxholeBuild([string]$Exe) {
    # Steam build 27386789 (December 15 2026). The native modules carry verified
    # addresses for exactly this executable (Native/explorer-build.h).
    # Label is $null for an executable the mod does not support.
    $supported = @{
        '3188251178EEFDFB01FD38F1AD3F4196CFE16C5C65197ED4E840C8851CEF8B43' = 'Steam build 27386789'
    }
    $hash = (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash
    return [pscustomobject]@{ Hash = $hash; Label = $supported[$hash] }
}
function Assert-SupportedFoxhole([string]$Exe) {
    $build = Get-FoxholeBuild $Exe
    if (-not $build.Label) {
        throw "Foxhole version mismatch at '$Exe'. This sandbox supports only Steam build 27386789. Found SHA-256 $($build.Hash)."
    }
    Write-Host "Foxhole executable: $($build.Label)."
}

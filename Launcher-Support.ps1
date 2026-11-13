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
function Assert-SupportedFoxhole([string]$Exe) {
    $expectedHash = '6CC174C5BC26242E4AD191871E35A67D9BAAD603E5AB88512F8701AA6CAE81E3'
    $actualHash = (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash
    if ($actualHash -ne $expectedHash) {
        throw "Foxhole version mismatch at '$Exe'. This sandbox requires the pinned Foxhole build (SHA-256 $expectedHash). Found SHA-256 $actualHash."
    }
}

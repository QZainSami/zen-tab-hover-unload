param(
  [string]$ProfilePath
)

$ErrorActionPreference = 'Stop'
try {
  if (Get-Process zen -ErrorAction SilentlyContinue) {
    throw 'Close Zen completely before installing.'
  }

  $profiles = @()
  if ($ProfilePath) {
    if (Test-Path -LiteralPath (Join-Path $ProfilePath 'chrome\sine-mods\mods.json')) {
      $profiles += $ProfilePath
    } else {
      throw "Could not find chrome\sine-mods\mods.json in '$ProfilePath'."
    }
  } else {
    $zenProfilesRoot = Join-Path $env:APPDATA 'zen\Profiles'
    if (Test-Path -LiteralPath $zenProfilesRoot) {
      $profiles = @(
        Get-ChildItem -LiteralPath $zenProfilesRoot -Directory |
          Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'chrome\sine-mods\mods.json') } |
          Select-Object -ExpandProperty FullName
      )
    }
  }

  if ($profiles.Count -eq 0) {
    throw 'No Zen profile with Sine Mods (chrome\sine-mods\mods.json) was found. Install Sine Mods first or pass -ProfilePath.'
  } elseif ($profiles.Count -eq 1) {
    $selectedProfile = $profiles[0]
  } else {
    Write-Host 'Multiple Zen profiles with Sine Mods found:'
    for ($i = 0; $i -lt $profiles.Count; $i++) {
      Write-Host "  [$($i + 1)] $($profiles[$i])"
    }
    $choice = Read-Host "Select profile number [1-$($profiles.Count)]"
    $index = 0
    if (![int]::TryParse($choice, [ref]$index) -or $index -lt 1 -or $index -gt $profiles.Count) {
      throw 'Invalid selection.'
    }
    $selectedProfile = $profiles[$index - 1]
  }

  $modsPath = Join-Path $selectedProfile 'chrome\sine-mods'
  $listPath = Join-Path $modsPath 'mods.json'
  $mods = Get-Content -LiteralPath $listPath -Raw | ConvertFrom-Json
  $manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'theme.json') -Raw | ConvertFrom-Json
  $backupPath = "$listPath.hover-unload-backup-$(Get-Date -Format yyyyMMdd-HHmmss)"
  Copy-Item -LiteralPath $listPath -Destination $backupPath
  $targetPath = Join-Path $modsPath 'local-hover-unload'
  New-Item -ItemType Directory -Path $targetPath -Force | Out-Null
  Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'hover-unload.uc.js') -Destination $targetPath
  Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'theme.json') -Destination $targetPath
  $mods | Add-Member -MemberType NoteProperty -Name 'local-hover-unload' -Value $manifest -Force
  $json = $mods | ConvertTo-Json -Depth 50
  [IO.File]::WriteAllText($listPath, $json, [Text.UTF8Encoding]::new($false))

  Write-Host "Installed Hover Unload into: $selectedProfile"
  Write-Host 'Your previous mod list is backed up at:'
  Write-Host $backupPath
  Write-Host 'Open Zen. In about:config, set sine.allow-unsafe-js to true to allow locally added JavaScript mods, then restart Zen.'
  Write-Host 'To remove it, use Remove mod next to Hover Unload in Sine Mods.'
} catch {
  Write-Host "Installation stopped: $($_.Exception.Message)" -ForegroundColor Red
}
Read-Host 'Press Enter to close'

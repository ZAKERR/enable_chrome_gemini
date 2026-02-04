param(
    [ValidateSet('menu','enable','restore','status')]
    [string]$Action = 'menu',
    [string]$LocalStatePath,
    [string[]]$ChromeUserDataPaths,
    [switch]$DryRun,
    [switch]$NoKill,
    [switch]$NoRestart,
    [switch]$NoLocale,
    [switch]$NoSeedClear,
    [switch]$NoBackup
)

Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'

function Resolve-MenuAction {
    while ($true) {
        Write-Host ''
        Write-Host '============================================'
        Write-Host ' Chrome Glic (Ask Gemini) Enable Tool (PS1)'
        Write-Host '============================================'
        Write-Host '[1] Enable (force JSON injection)'
        Write-Host '[2] Restore'
        Write-Host '[3] Status (print only)'
        Write-Host '[4] Exit'
        Write-Host ''
        $choice = Read-Host 'Choose [1-4]'
        switch ($choice) {
            '1' { return 'enable' }
            '2' { return 'restore' }
            '3' { return 'status' }
            '4' { return 'exit' }
            default { Write-Host 'Invalid choice.' -ForegroundColor Yellow }
        }
    }
}

function Get-ChromeUserDataPaths {
    param([string[]]$OverridePaths)
    if ($OverridePaths -and $OverridePaths.Count -gt 0) { return $OverridePaths }
    $base = Join-Path $env:LOCALAPPDATA 'Google'
    @(
        (Join-Path $base 'Chrome\User Data'),
        (Join-Path $base 'Chrome Beta\User Data'),
        (Join-Path $base 'Chrome Dev\User Data'),
        (Join-Path $base 'Chrome SxS\User Data')
    ) | Where-Object { Test-Path $_ }
}

function Write-Utf8NoBom {
    param([string]$Path, [string]$Text)
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Text, $enc)
}

function Set-NoteProperty {
    param(
        [Parameter(Mandatory=$true)]$Object,
        [Parameter(Mandatory=$true)][string]$Name,
        [Parameter(Mandatory=$true)]$Value
    )
    $Object | Add-Member -MemberType NoteProperty -Name $Name -Value $Value -Force
}

function Set-IsGlicEligibleRecursive {
    param($Object, [bool]$Value)
    if ($null -eq $Object) { return }

    if ($Object -is [System.Management.Automation.PSCustomObject]) {
        foreach ($prop in $Object.PSObject.Properties) {
            if ($prop.Name -eq 'is_glic_eligible') {
                try { $prop.Value = $Value } catch { Set-NoteProperty -Object $Object -Name 'is_glic_eligible' -Value $Value }
            }
            Set-IsGlicEligibleRecursive -Object $prop.Value -Value $Value
        }
        return
    }

    if ($Object -is [System.Collections.IDictionary]) {
        foreach ($key in @($Object.Keys)) {
            if ($key -eq 'is_glic_eligible') { $Object[$key] = $Value }
            Set-IsGlicEligibleRecursive -Object $Object[$key] -Value $Value
        }
        return
    }

    if ($Object -is [System.Collections.IList] -and $Object -isnot [string]) {
        foreach ($item in $Object) {
            Set-IsGlicEligibleRecursive -Object $item -Value $Value
        }
        return
    }
}

function Get-PermanentConsistencyVersion {
    param($JsonObject)
    if ($null -eq $JsonObject) { return '1' }
    $prop = $JsonObject.PSObject.Properties['variations_permanent_consistency_country']
    if ($prop -and $prop.Value -is [Array] -and $prop.Value.Count -gt 0) {
        $v = $prop.Value[0]
        if ($v -is [string] -and $v.Trim().Length -gt 0) { return $v }
    }
    '1'
}

function Backup-FileIfNeeded {
    param([string]$Path, [switch]$Skip)
    if ($Skip) { return $null }
    $ts = Get-Date -Format 'yyyyMMdd_HHmmss'
    $backupPath = "$Path.bak.$ts"
    Copy-Item -LiteralPath $Path -Destination $backupPath -Force
    $backupPath
}

function Get-ChromeExePaths {
    $paths = @()
    $procs = Get-Process chrome -ErrorAction SilentlyContinue
    if ($procs) {
        foreach ($p in $procs) {
            try { if ($p.Path) { $paths += $p.Path } } catch {}
        }
    }
    $paths | Select-Object -Unique
}

function Stop-ChromeIfNeeded {
    param([switch]$Skip)
    if ($Skip) { return @() }
    $exePaths = Get-ChromeExePaths
    $procs = Get-Process chrome -ErrorAction SilentlyContinue
    if ($procs) {
        foreach ($p in $procs) {
            try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {}
        }
        Start-Sleep -Seconds 2
    }
    $exePaths
}

function Start-ChromeIfNeeded {
    param([string[]]$ExePaths, [switch]$Skip)
    if ($Skip) { return }
    if (-not $ExePaths) { return }
    foreach ($p in ($ExePaths | Select-Object -Unique)) {
        if ($p) { Start-Process -FilePath $p | Out-Null }
    }
}

function Patch-LocalStateFile {
    param([string]$Path, [string]$Mode)

    $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $json = $raw | ConvertFrom-Json

    if ($Mode -eq 'enable') {
        Set-NoteProperty -Object $json -Name 'is_glic_eligible' -Value $true
        Set-IsGlicEligibleRecursive -Object $json -Value $true
        Set-NoteProperty -Object $json -Name 'variations_country' -Value 'us'
        $ver = Get-PermanentConsistencyVersion -JsonObject $json
        Set-NoteProperty -Object $json -Name 'variations_permanent_consistency_country' -Value @($ver, 'us')
        if (-not $NoLocale) {
            if (-not $json.PSObject.Properties['intl'] -or $null -eq $json.intl) {
                Set-NoteProperty -Object $json -Name 'intl' -Value @{ app_locale = 'en-US' }
            } else {
                    $json.intl | Add-Member -MemberType NoteProperty -Name 'app_locale' -Value 'en-US' -Force
            }
        }
        if (-not $NoSeedClear) {
            if ($json.PSObject.Properties['variations_seed_native_stored']) { $json.variations_seed_native_stored = '' }
        }
    }
    elseif ($Mode -eq 'restore') {
        Set-NoteProperty -Object $json -Name 'is_glic_eligible' -Value $false
        Set-IsGlicEligibleRecursive -Object $json -Value $false
        Set-NoteProperty -Object $json -Name 'variations_country' -Value 'cn'
        if (-not $NoLocale) {
            if (-not $json.PSObject.Properties['intl'] -or $null -eq $json.intl) {
                Set-NoteProperty -Object $json -Name 'intl' -Value @{ app_locale = 'zh-CN' }
            } else {
                $json.intl | Add-Member -MemberType NoteProperty -Name 'app_locale' -Value 'zh-CN' -Force
            }
        }
    }

    $out = $json | ConvertTo-Json -Depth 100 -Compress
    if (-not $DryRun) { Write-Utf8NoBom -Path $Path -Text $out }

    $out
}

function Invoke-Status {
    param([string[]]$Targets)
    foreach ($t in $Targets) {
        try {
            $raw = Get-Content -LiteralPath $t -Raw -Encoding UTF8
            $j = $raw | ConvertFrom-Json
            $ig = $j.PSObject.Properties['is_glic_eligible']
            $vc = $j.PSObject.Properties['variations_country']
            $vp = $j.PSObject.Properties['variations_permanent_consistency_country']
            $igv = if ($ig) { $ig.Value } else { $null }
            $vcv = if ($vc) { $vc.Value } else { $null }
            $vpv = if ($vp) { ($vp.Value | ConvertTo-Json -Compress) } else { $null }
            Write-Host $t
            Write-Host "  is_glic_eligible: $igv"
            Write-Host "  variations_country: $vcv"
            Write-Host "  variations_permanent_consistency_country: $vpv"
        } catch {
            Write-Host "Failed: $t : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

function Invoke-Apply {
    param([string]$Mode, [string[]]$Targets)
    $exePaths = Stop-ChromeIfNeeded -Skip:$NoKill
    foreach ($t in $Targets) {
        try {
            Write-Host "Updating: $t" -ForegroundColor Yellow
            Backup-FileIfNeeded -Path $t -Skip:$NoBackup | Out-Null
            Patch-LocalStateFile -Path $t -Mode $Mode | Out-Null
            Write-Host "OK: $t" -ForegroundColor Green
        } catch {
            Write-Host "Failed: $t : $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    Start-ChromeIfNeeded -ExePaths $exePaths -Skip:$NoRestart
}

$targets = @()
if ($LocalStatePath) {
    $targets = @($LocalStatePath)
} else {
    foreach ($ud in (Get-ChromeUserDataPaths -OverridePaths $ChromeUserDataPaths)) {
        $ls = Join-Path $ud 'Local State'
        if (Test-Path $ls) { $targets += $ls }
    }
}

if (-not $targets -or $targets.Count -eq 0) {
    Write-Host 'No Local State files found.' -ForegroundColor Yellow
    exit 2
}

if ($Action -eq 'menu') {
    while ($true) {
        $picked = Resolve-MenuAction
        if ($picked -eq 'exit') { break }
        if ($picked -eq 'status') {
            Invoke-Status -Targets $targets
        } else {
            Invoke-Apply -Mode $picked -Targets $targets
        }
        Write-Host ''
        $after = Read-Host 'Press Enter to return to menu, or type q to quit'
        if ($after -match '^(q|quit|exit)$') { break }
    }
    Read-Host 'Press Enter to close'
    exit 0
}

if ($Action -eq 'status') {
    Invoke-Status -Targets $targets
    exit 0
}

Invoke-Apply -Mode $Action -Targets $targets

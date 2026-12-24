param(
    [string]$Godot = "godot",
    [switch]$Extended
)

# Run one instance at a time and keep the player's real profile untouched.
$ErrorActionPreference = "Stop"
$originalProfile = $env:APPDATA
$oldExplore = $env:QA_EXPLORE
$oldSeed = $env:QA_MAP_SEED
$oldDodge = $env:QA_DODGE
$oldBattleSeed = $env:QA_BATTLE_SEED
Push-Location (Split-Path -Parent $PSScriptRoot)
function Invoke-HordefallTest([string]$Name, [switch]$Window) {
    $folder = if ($Name -eq "expedition_save") { "profile-exp18" } else { "profile-exp19" }
    $env:APPDATA = (New-Item -ItemType Directory -Force -Path "qa/$folder").FullName
    $options = @("--headless")
    if ($Window) { $options = @("--resolution", "1280x720") }
    $log = "qa/check-$Name.log"
    $ErrorActionPreference = "Continue"
    & $Godot --path game @options --script "../qa/$Name.gd" --quit-after 2400 *> $log
    $code = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    $output = Get-Content -Raw $log
    if ($code -ne 0 -or $output -match "ERROR:|FAIL \[" -or $output -notmatch "(PASS|Errors|Failures|Issues) \[\]") {
        Get-Content $log -Tail 20
        throw "Test failed or did not finish ($Name)"
    }
    Write-Output "PASS $Name"
}
try {
    $env:QA_EXPLORE = $null
    $env:QA_MAP_SEED = $null
    $env:QA_DODGE = $null
    $env:QA_BATTLE_SEED = $null
    $env:APPDATA = (New-Item -ItemType Directory -Force -Path "qa/profile-exp19").FullName
    # A fresh Windows import can stop during font conversion. Leave the
    # first log intact and retry once with Godot's detailed import log.
    $ErrorActionPreference = "Continue"
    & $Godot --path game --headless --verbose --import *> qa/check-import.log
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "First import failed ($LASTEXITCODE). Retrying once."
        & $Godot --path game --headless --verbose --import *> qa/check-reimport.log
    }
    $ErrorActionPreference = "Stop"
    if ($LASTEXITCODE -ne 0) { throw "Godot import failed ($LASTEXITCODE)" }
    foreach ($name in "contracts","consequences","roster","regions","endless","survive") {
        Invoke-HordefallTest $name
    }
    foreach ($name in "layout","sections","destruction","expedition","expedition_save","operation","persistence","protocols","alphas","alpha_art","lab","departure","military","front","service","outfits","companions","dusk","paint","routes","reinforcements","drill","builds","bypass","rooms","reactions","preferences","incoming","last_hits","specimens","encounters","specialists","mobile","phone","startup") {
        Invoke-HordefallTest $name -Window
    }
    if ($Extended) {
        Invoke-HordefallTest "pressure" -Window
        Invoke-HordefallTest "field_catalog"
        $env:QA_MAP_SEED = "7292"
        Invoke-HordefallTest "regions"
        $env:QA_EXPLORE = "1"
        Invoke-HordefallTest "survive"
    }
} finally {
    $env:APPDATA = $originalProfile
    $env:QA_EXPLORE = $oldExplore
    $env:QA_MAP_SEED = $oldSeed
    $env:QA_DODGE = $oldDodge
    $env:QA_BATTLE_SEED = $oldBattleSeed
    Pop-Location
}

# Copy source files only. The test entry point must never ship with the game.
param([string]$Godot="godot", [switch]$Android)
$ErrorActionPreference="Stop"
$dir=(New-Item -ItemType Directory -Force -Path qa/render-project).FullName
Get-ChildItem game/* -File -Exclude export_credentials.cfg,*.log |Copy-Item -Destination $dir -Force
Copy-Item game/sounds -Destination $dir -Recurse -Force
Copy-Item qa/render_probe.gd -Destination $dir -Force
(Get-Content "$dir/main.tscn" -Raw).Replace("res://main.gd","res://render_probe.gd")|Set-Content "$dir/main.tscn" -Encoding ascii
(Get-Content "$dir/export_presets.cfg" -Raw).Replace("com.rotgun.survival","com.hordefall.renderprobe")|Set-Content "$dir/export_presets.cfg" -Encoding ascii
$ErrorActionPreference="Continue"
& $Godot --headless --path $dir --import *> qa/render-import.log
if($LASTEXITCODE -or (Select-String -Path qa/render-import.log -Pattern "SCRIPT ERROR:" -Quiet)){throw "See qa/render-import.log"}
if($Android){
 & $Godot --headless --path $dir --export-debug Android "$PWD/qa/render-probe.apk" *> qa/render-export.log
 if($LASTEXITCODE){Get-Content qa/render-export.log -Tail 10;throw "APK export failed"}
}
$profileRoot=$env:APPDATA
try {
 $env:APPDATA=(New-Item -ItemType Directory -Force -Path qa/profile-render).FullName
 & $Godot --path $dir --resolution 2400x1080 --quit-after 400 *> qa/render-desktop.log
 $exitCode=$LASTEXITCODE
 $output=Get-Content qa/render-desktop.log
 $output |Select-String 'Probe |ERROR:'
 if($exitCode -or ($output -match "ERROR:") -or !($output -match "Probe finished")){throw "Probe failed"}
} finally {
 $env:APPDATA=$profileRoot
}

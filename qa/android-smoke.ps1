# Run from the repository root after the Godot Android export has finished.
# Uses a disposable, read-only AVD session. Coordinates target 2400x1080 in landscape.
param(
 [switch]$Touch,
 [switch]$Probe,
 [switch]$Layout,
 [Parameter(Mandatory=$true)][ValidatePattern('^[A-Za-z0-9_.-]+$')][string]$Avd,
 [ValidateRange(5554,5682)][int]$Port=5578,
 [string]$Sdk="$env:LOCALAPPDATA/Android/Sdk"
)
if ($Port % 2 -ne 0) { throw "An even emulator port is required" }
if (($Touch -and $Probe) -or ($Layout -and ($Touch -or $Probe))) {throw "Choose one smoke test"}
$apk=if($Probe){"qa/render-probe.apk"}else{"build/HordefallProtocol.apk"}
if (!(Test-Path -LiteralPath $apk)) { throw "Build $apk first" }
$adb="$sdk/platform-tools/adb.exe"
$serial="emulator-$Port"
$pkg=if($Probe){"com.hordefall.renderprobe"}else{"com.rotgun.survival"}
if (!((& "$sdk/emulator/emulator.exe" -list-avds) -contains $Avd)) {throw "Missing AVD"}
if((& $adb devices) -match $serial){throw "Port $Port in use"}
function Save-QAScreen([string]$name) {
 Start-Sleep -Milliseconds 900
 for($attempt=0;$attempt -lt 4;$attempt++){
  $result=Start-Process -WindowStyle Hidden -FilePath $adb -ArgumentList "-s $serial exec-out screencap -p" -RedirectStandardOutput "$PWD/qa/android113-$name.png" -PassThru
  # Wait only for the client. A reconnected adb server lives beyond this command.
  $result.WaitForExit()
  if((Get-Item "$PWD/qa/android113-$name.png").Length -gt 100){return}
  Start-Sleep -Seconds 2
 }
 throw "Screenshot failed"
}
function Invoke-QATap([int]$x,[int]$y) {
 & $adb -s $serial shell input tap $x $y
 Start-Sleep -Milliseconds 530
}
$sim=Start-Process -WindowStyle Hidden -FilePath "$sdk/emulator/emulator.exe" -ArgumentList "-avd $Avd -port $Port -memory 2048 -cores 4 -read-only -no-window -no-snapshot -gpu host -no-audio -no-boot-anim -no-metrics" -PassThru -RedirectStandardError "$PWD/qa/avd113-stderr.log" -RedirectStandardOutput "$PWD/qa/avd113-stdout.log"
try {
 for($i=0;$i -lt 110;$i++){
   Start-Sleep -Seconds 1
   if((& $adb -s $serial shell getprop sys.boot_completed 2>$null) -eq '1'){break}
   if($sim.HasExited){Get-Content qa/avd113-stderr.log -Tail 5;throw "Emulator exited"}
 }
 if($i -ge 110){throw "Emulator not ready"}
 $size=& $adb -s $serial shell wm size
 if ("$size" -notmatch "1080x2400|2400x1080"){throw "Use a 1080x2400 AVD"}
 # boot_completed can precede the package manager on a cold boot.
 for ($attempt=0;$attempt -lt 3;$attempt++){
  Start-Sleep -Seconds 3
  & $adb -s $serial install --no-incremental --no-streaming -r $apk
  if($LASTEXITCODE -eq 0){break}
 }
 if($attempt -eq 3){throw "Install failed"}
 & $adb -s $serial shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 *> qa/monkey113.log
 if($Probe){
  Start-Sleep -Seconds 3
  $probePid=& $adb -s $serial shell pidof $pkg
  if(!$probePid){throw "Probe did not launch"}
  for($i=0;$i -lt 90;$i++){
   Start-Sleep -Seconds 2
   $logs=& $adb -s $serial logcat -d --pid=$probePid -s godot AndroidRuntime
   if($logs -match "Probe finished|SCRIPT ERROR|FATAL EXCEPTION|ERROR:"){break}
  }
  $logs |Set-Content qa/render-android.log
  $logs |Select-String 'Probe|ERROR:|FATAL EXCEPTION'
  if(!($logs -match "Probe finished") -or ($logs -match "SCRIPT ERROR|FATAL EXCEPTION|ERROR:")){throw "Inspect qa/render-android.log"}
  $shot=Start-Process -WindowStyle Hidden -FilePath $adb -ArgumentList "-s $serial exec-out run-as $pkg cat files/probe.png" -RedirectStandardOutput "$PWD/qa/render-android.png" -PassThru
  $shot.WaitForExit()
  if((Get-Item qa/render-android.png).Length -lt 100){throw "Missing probe screenshot"}
  return
 }
 for($i=0;$i -lt 24;$i++){
  Start-Sleep -Seconds 2
  Save-QAScreen "menu"
  if($Touch -and $i -lt 5){Copy-Item -LiteralPath "qa/android113-menu.png" -Destination "qa/android113-boot$i.png" -Force}
  if((Get-Item qa/android113-menu.png).Length -gt 700000){break}
 }
 Start-Sleep -Seconds 2
 if($Layout){
  # Use a clean AVD. Menu to settings,  fixed sticks, strong assist and Vietnamese.
  Invoke-QATap 635 712
  Invoke-QATap 876 438
  Invoke-QATap 1469 530
  Invoke-QATap 1469 790
  Save-QAScreen "advanced"
  Invoke-QATap 950 257
  Invoke-QATap 945 530
  Save-QAScreen "editor"
  Invoke-QATap 1200 395
  Invoke-QATap 1200 483
  Invoke-QATap 1200 573
  & $adb -s $serial shell input swipe 2176 613 2058 526 820
  Save-QAScreen "layout"
  Invoke-QATap 1200 772
  Invoke-QATap 1193 942
  Save-QAScreen "layout-options"
  Invoke-QATap 1193 942
  Invoke-QATap 635 613
  Start-Sleep -Seconds 13
  Save-QAScreen "range"
  # The API 36 image reserves about 136 px at the left edge in landscape.
  Invoke-QATap 133 292
  Save-QAScreen "margin"
  Invoke-QATap 211 292
  Save-QAScreen "graft"
  $swipe=Start-Process -WindowStyle Hidden -FilePath $adb -ArgumentList "-s $serial shell input swipe 868 1016 1050 589 4200" -PassThru
  Start-Sleep -Milliseconds 900
  Save-QAScreen "aim-throw"
  $swipe.WaitForExit()
  Save-QAScreen "thrown"
  & $adb -s $serial shell input swipe 638 612 836 515 1500
  Save-QAScreen "rocket"
  & $adb -s $serial shell input keyevent KEYCODE_HOME
  Start-Sleep -Seconds 3
  & $adb -s $serial shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 *> qa/return115.log
  Start-Sleep -Seconds 3
  Save-QAScreen "refocus"
  & $adb -s $serial logcat -d -s godot AndroidRuntime *> qa/avd115app.log
  if (!(& $adb -s $serial shell pidof $pkg) -or (Select-String -Quiet -Path qa/avd115app.log -Pattern "SCRIPT ERROR|FATAL EXCEPTION|ERROR:")){throw "Inspect qa/avd115app.log"}
  Write-Output "Review qa/android113-{layout,graft,aim-throw,thrown,rocket,refocus}.png"
  return
 }
 Invoke-QATap 635 404
 Save-QAScreen "brief"
 Invoke-QATap 1176 912
 Save-QAScreen "focus"
 Invoke-QATap 1540 353
 Invoke-QATap 714 918
 Save-QAScreen "choice"
 Invoke-QATap 616 820
 Save-QAScreen "profile"
 Invoke-QATap 714 918
 if($Touch){Invoke-QATap 1760 270;Invoke-QATap 1760 270}
 Invoke-QATap 1690 918
 if($Touch){Save-QAScreen "loading"}
 Start-Sleep -Seconds 15
 Save-QAScreen "drill"
 Invoke-QATap 1200 912
 Invoke-QATap 1200 393
 Invoke-QATap 1664 393
 Invoke-QATap 1664 726
 Save-QAScreen "encounters"
 if($Touch){
  # Keep weapon and class choices isolated in the temporary practice profile.
  Invoke-QATap 1200 912
  Invoke-QATap 714 810
  & $adb -s $serial shell "input tap 828 368; input tap 828 449; input tap 828 534; input tap 828 611; input tap 828 703; input tap 828 785; input tap 1510 368"
  Save-QAScreen "specialization"
  Invoke-QATap 711 923
  Invoke-QATap 711 923
  Save-QAScreen "controls"
  & $adb -s $serial shell input swipe 356 802 560 696 1150
  Save-QAScreen "move"
  Invoke-QATap 356 802
  & $adb -s $serial shell input swipe 2175 820 1856 669 1600
  Save-QAScreen "cast"
  Start-Sleep -Seconds 8
  Save-QAScreen "high"
  Invoke-QATap 2331 65
  Invoke-QATap 1190 737
  Invoke-QATap 957 619
  Invoke-QATap 1462 351
  Invoke-QATap 876 438
  Invoke-QATap 1469 436
  Save-QAScreen "options"
  Invoke-QATap 1193 942
  Invoke-QATap 1211 522
  Start-Sleep -Seconds 8
  Save-QAScreen "low"
  Invoke-QATap 315 387
  Save-QAScreen "back-drill"
 }
 Invoke-QATap 1690 918
 Start-Sleep -Seconds 3
 Save-QAScreen "exit"
 Invoke-QATap 1200 824
 Start-Sleep -Milliseconds 15200
 Invoke-QATap 2252 52
 Save-QAScreen "field"
 Invoke-QATap 2196 70
 Save-QAScreen "atlas"
 Invoke-QATap 714 918
 if($Touch){ & $adb -s $serial shell input swipe 352 592 550 524 3400 }
 else{ & $adb -s $serial shell input swipe 1982 679 2208 613 3400 }
 Invoke-QATap 2332 65
 Save-QAScreen "pause"
 & $adb -s $serial shell am force-stop $pkg
 & $adb -s $serial shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 *> qa/monkey113b.log
 for($i=0;$i -lt 24;$i++){
  Start-Sleep -Seconds 2
  Save-QAScreen "again"
  if((Get-Item qa/android113-again.png).Length -gt 700000){break}
 }
 Start-Sleep -Seconds 2
 Invoke-QATap 635 404
 Start-Sleep -Seconds 15
 Save-QAScreen "resume"
 if (!(& $adb -s $serial shell pidof $pkg)){throw "App stopped"}
 & $adb -s $serial logcat -d -s godot AndroidRuntime *> qa/avd113app.log
 Get-Content qa/avd113app.log|Select-String "SCRIPT ERROR|FATAL EXCEPTION|ERROR:|WARNING:"|Select-Object -Last 8
 if (Select-String -Quiet -Path qa/avd113app.log -Pattern "SCRIPT ERROR|FATAL EXCEPTION|ERROR:"){throw "Inspect qa/avd113app.log"}
 if($Touch){
  $training=Get-Content qa/avd113app.log |Select-String 'Training .*FPS'
  foreach($scale in 100,70){
   $values=@($training|ForEach-Object {
    if($_.Line -match "Training +([0-9.]+) FPS .* $scale% 3D"){[double]::Parse($Matches[1],[Globalization.CultureInfo]::InvariantCulture)}
   } |Sort-Object)
   if($values.Count -lt 3){throw "Missing training samples at $scale%"}
   $middle=[Math]::Floor($values.Count/2)
   $median=($values[$middle]+$values[$values.Count-1-$middle])/2
   Write-Output "$scale% 3D, $($values.Count) samples, median $median FPS"
  }
 }
 Write-Output "App running after relaunch. Review qa/android113-*.png for UI and gameplay."
}finally{ & $adb -s $serial emu kill }

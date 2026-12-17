#Requires -Version 5.1
#Requires -RunAsAdministrator
param(
    [ValidateRange(0,100)][int]$Volume = 50,
    [ValidateRange(0,3600)][int]$DelaySeconds = 30,
    [ValidateRange(1,60)][int]$IntervalMinutes = 1,
    [string]$DeviceId = 'NVIDIA Broadcast\Device\Microphone\Capture'
)
$ErrorActionPreference = 'Stop'
$folder = Join-Path $env:LOCALAPPDATA 'BroadcastVolumeFix'
$taskName = 'NVIDIA Broadcast Volume Fix'
New-Item -ItemType Directory -Path $folder -Force | Out-Null
$zip = Join-Path $folder 'soundvolumeview.zip'
$exe = Join-Path $folder 'SoundVolumeView.exe'
Invoke-WebRequest -UseBasicParsing -Uri 'https://www.nirsoft.net/utils/soundvolumeview-x64.zip' -OutFile $zip
Expand-Archive -LiteralPath $zip -DestinationPath $folder -Force
Remove-Item -LiteralPath $zip -Force
if (-not (Test-Path -LiteralPath $exe)) { throw 'SoundVolumeView.exe not found.' }
$user = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$argument = '/SetVolume "{0}" {1}' -f $DeviceId, $Volume
$action = New-ScheduledTaskAction -Execute $exe -Argument $argument
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $user
$trigger.Delay = "PT${DelaySeconds}S"
$initialTrigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes($IntervalMinutes) -RepetitionInterval (New-TimeSpan -Minutes $IntervalMinutes)
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger @($trigger, $initialTrigger) -Settings $settings -User $user -Force | Out-Null
$task = Get-ScheduledTask -TaskName $taskName
$task.Triggers[0].Repetition.Interval = "PT${IntervalMinutes}M"
$task.Triggers[0].Repetition.StopAtDurationEnd = $false
Set-ScheduledTask -InputObject $task | Out-Null
Start-ScheduledTask -TaskName $taskName
Write-Host "Installed: $Volume% volume, ${DelaySeconds}s logon delay, ${IntervalMinutes}m interval." -ForegroundColor Green
Get-ScheduledTask -TaskName $taskName | Select-Object TaskName, State

# NVIDIA Broadcast Volume Fix

A lightweight Windows workaround for NVIDIA Broadcast microphone volume resetting when using NVIDIA Broadcast and ShadowPlay.

## Features

- Sets the NVIDIA Broadcast virtual microphone volume to 50%.
- Runs 30 seconds after Windows logon, then every minute indefinitely.
- Uses Windows Task Scheduler; no persistent background script.
- Downloads SoundVolumeView directly from NirSoft; no third-party binaries are bundled.

## Requirements

- Windows 10/11 x64, Windows PowerShell 5.1 or newer.
- NVIDIA Broadcast installed and its microphone endpoint available.
- Internet access during installation and an administrator PowerShell session under your usual Windows account.

## Recommended Windows Audio Settings

As an additional troubleshooting measure, disable exclusive mode for the NVIDIA Broadcast virtual microphone:

1. Press `Win + R`, type `mmsys.cpl`, and press Enter.
2. Open the **Recording** tab.
3. Double-click **Microphone (NVIDIA Broadcast)**.
4. Open the **Advanced** tab.
5. Under **Exclusive Mode**, uncheck both options (uncheck the priority option first if necessary):
   - **Allow applications to take exclusive control of this device**
   - **Give exclusive mode applications priority**
6. Click **Apply**, then **OK**.

These settings are optional and may help prevent audio device conflicts. They do not guarantee that applications cannot change the microphone volume. The installer does not change these settings automatically.

## Installation

Download this repository using **Code > Download ZIP**, extract it, open PowerShell as administrator in the extracted folder, and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

The installer triggers the task immediately and creates a repeating time-based trigger so no reboot is required. A logon trigger also runs after the configured delay. Both triggers can fire after a reboot, potentially causing extra harmless volume assignments. Concurrent instances are ignored. The task overwrites manual changes to the microphone level.

Optional custom settings:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Volume 50 -DelaySeconds 30 -IntervalMinutes 1
```

The default endpoint identifier is `NVIDIA Broadcast\Device\Microphone\Capture`. If it differs on your system, open SoundVolumeView from `%LOCALAPPDATA%\BroadcastVolumeFix`, find the NVIDIA Broadcast capture device, and use its Command-Line Friendly ID with `-DeviceId` when running the installer.

## Verification

```powershell
(Get-ScheduledTask -TaskName 'NVIDIA Broadcast Volume Fix').Triggers[0] | Format-List Delay
(Get-ScheduledTask -TaskName 'NVIDIA Broadcast Volume Fix').Triggers[0].Repetition | Format-List Interval,Duration,StopAtDurationEnd
Get-ScheduledTaskInfo -TaskName 'NVIDIA Broadcast Volume Fix'
```

Expected: `PT30S`, `PT1M`, empty duration and `False`. Set the microphone to 100% immediately after installation and verify it returns to 50% within about a minute. A ready task or successful process exit alone does not prove the correct endpoint was changed.

## Uninstallation

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

This removes the scheduled task and downloaded utility, not NVIDIA Broadcast itself.

## Credits

[SoundVolumeView by NirSoft](https://www.nirsoft.net/utils/sound_volume_view.html). This is an unofficial workaround and is not affiliated with NVIDIA or NirSoft.

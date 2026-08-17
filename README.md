# Auto USB Clicker Remap

This project watches for a specific USB device and starts/stops a key remap script when it is inserted or removed.

## Device target

- Vendor ID: `1919`
- Product ID: `1919`
- Match string: `VID_1919&PID_1919`

## Mapping

- Up -> PageUp
- Down -> PageDown

## Install

1. Install AutoHotkey from https://www.autohotkey.com/
2. Open PowerShell in this folder.
3. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\watch-clicker.ps1
```

## Notes

- This is a Windows-only script.
- The watcher loops forever and checks every 2 seconds.
- If the clicker is not connected, the remap script is stopped.
- If the clicker is connected, the remap script is started.

## Customize

Update the `TargetMatch` in `watch-clicker.ps1` if your device ID differs and change the remap lines in `clicker-remap.ahk` if you want different keys.

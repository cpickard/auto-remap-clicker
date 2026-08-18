# Auto USB Clicker Remap

An event-driven AutoHotkey v2 script that automatically enables key remapping when a specific USB presentation clicker is plugged in, and disables it when unplugged.

## Device Target

- **Hardware ID:** `VID_1919&PID_1919`

## Key Mapping

- `Up` -> `PageUp`
- `Down` -> `PageDown`

## Requirements

- Windows 10 / 11
- [AutoHotkey v2](https://www.autohotkey.com/)

## Usage

1. Run [`clicker-remap.ahk`](clicker-remap.ahk).
2. *(Optional)* To start automatically with Windows, place a shortcut to [`clicker-remap.ahk`](clicker-remap.ahk) in your Startup folder (`Win + R` -> `shell:startup`).

## Customization

- **Target Device:** Modify `TargetPattern` in [`clicker-remap.ahk`](clicker-remap.ahk) if your device VID/PID differs.
- **Key Mappings:** Modify the `RemapUp` and `RemapDown` functions in [`clicker-remap.ahk`](clicker-remap.ahk) to change the mapped keys.

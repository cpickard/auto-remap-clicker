#Requires AutoHotkey v2.0
#SingleInstance Force

; ==============================================================================
; Configuration
; ==============================================================================
; Hardware target pattern (WQL LIKE syntax with % wildcards)
global TargetPattern := "%VID_1919&PID_1919%"

; ==============================================================================
; Register for Windows Device Notifications
; ==============================================================================
; Without RegisterDeviceNotification, Windows does not broadcast USB arrival/removal
; notifications to hidden background script windows.
DEV_BROADCAST_DEVICEINTERFACE := Buffer(32, 0)
NumPut("UInt", 32, DEV_BROADCAST_DEVICEINTERFACE, 0) ; dbcc_size
NumPut("UInt", 5,  DEV_BROADCAST_DEVICEINTERFACE, 4) ; DBT_DEVTYP_DEVICEINTERFACE = 5

DEVICE_NOTIFY_ALL_INTERFACE_CLASSES := 4
hDevNotify := DllCall("RegisterDeviceNotificationW"
    , "Ptr", A_ScriptHwnd
    , "Ptr", DEV_BROADCAST_DEVICEINTERFACE
    , "UInt", DEVICE_NOTIFY_ALL_INTERFACE_CLASSES
    , "Ptr"
)

; Listen for WM_DEVICECHANGE (0x0219)
OnMessage(0x0219, OnDeviceChange)

; Customize tray icon tooltip
A_IconTip := "USB Clicker Auto-Remapper"

; Check current state immediately on startup
CheckDeviceState()

; ==============================================================================
; Event Handler & State Management
; ==============================================================================
OnDeviceChange(wParam, lParam, msg, hwnd) {
    ; DBT_DEVICEARRIVAL = 0x8000, DBT_DEVICEREMOVECOMPLETE = 0x8004, DBT_DEVNODES_CHANGED = 0x0007
    ; Debounce with a short timer so the PnP subsystem finishes updating before we query WMI
    SetTimer(CheckDeviceState, -400)
}

CheckDeviceState() {
    static isRemapActive := false
    
    connected := IsClickerConnected()
    
    if (connected && !isRemapActive) {
        ; Enable remapping
        Hotkey("*Up", RemapUp, "On")
        Hotkey("*Down", RemapDown, "On")
        isRemapActive := true
        A_IconTip := "USB Clicker Remap: ACTIVE"
    } 
    else if (!connected && isRemapActive) {
        ; Disable remapping
        Hotkey("*Up", RemapUp, "Off")
        Hotkey("*Down", RemapDown, "Off")
        isRemapActive := false
        A_IconTip := "USB Clicker Remap: Inactive"
    }
}

IsClickerConnected() {
    try {
        wmi := ComObjGet("winmgmts:\\.\root\cimv2")
        query := "SELECT DeviceID FROM Win32_PnPEntity WHERE Present = True AND DeviceID LIKE '" . TargetPattern . "'"
        colDevices := wmi.ExecQuery(query)
        for dev in colDevices {
            return true
        }
    } catch {
        return false
    }
    return false
}

; ==============================================================================
; Remapping Hotkeys
; ==============================================================================
RemapUp(hotkeyName) {
    Send("{PgUp}")
}

RemapDown(hotkeyName) {
    Send("{PgDn}")
}

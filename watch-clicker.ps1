# Watch for a USB clicker and start/stop a remap script when it is inserted/removed.
# Device match: VID_1919&PID_1919
# Key mapping: Up -> PageUp, Down -> PageDown

$TargetMatch = "VID_1919&PID_1919"
$AhkScript = Join-Path $PSScriptRoot "clicker-remap.ahk"

function Test-ClickerConnected {
    foreach ($device in Get-PnpDevice -ErrorAction SilentlyContinue) {
        if ($device.InstanceId -and $device.InstanceId -match [regex]::Escape($TargetMatch)) {
            return $true
        }
    }

    return $false
}

function Start-Remap {
    $ahk = Get-Command AutoHotkey.exe -ErrorAction SilentlyContinue
    if (-not $ahk) {
        Write-Error "AutoHotkey is not installed or not on PATH. Install AutoHotkey and retry."
        return
    }

    $process = Get-CimInstance Win32_Process -Filter "Name = 'AutoHotkey.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -match [regex]::Escape($AhkScript) }

    if (-not $process) {
        Start-Process "AutoHotkey.exe" -ArgumentList "`"$AhkScript`"" -WindowStyle Hidden
        Write-Host "Remap enabled for clicker VID_1919&PID_1919"
    }
}

function Stop-Remap {
    $process = Get-CimInstance Win32_Process -Filter "Name = 'AutoHotkey.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -match [regex]::Escape($AhkScript) }

    foreach ($p in $process) {
        Stop-Process -Id $p.ProcessId -Force
    }

    if ($process) {
        Write-Host "Remap disabled"
    }
}

# Ensure the AutoHotkey file exists before the script starts.
if (-not (Test-Path $AhkScript)) {
    throw "Missing remap script: $AhkScript"
}

# Initial state
if (Test-ClickerConnected) {
    Start-Remap
} else {
    Stop-Remap
}

Write-Host "Watching for USB clicker insert/remove..."
while ($true) {
    Start-Sleep -Seconds 2

    if (Test-ClickerConnected) {
        Start-Remap
    }
    else {
        Stop-Remap
    }
}

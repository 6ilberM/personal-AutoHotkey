#Persistent
#NoEnv
#SingleInstance Force
SetTitleMatchMode, 2

global zenExe := "C:\ProgramFiles\ZenBrowser\zen.exe"
global codecksURL := "https://6ilberm.codecks.io/"


ProcessExist(ProcessName) {
    Process, Exist, %ProcessName%
    return ErrorLevel
}

; Function to smart launch programs
SmartLaunch(windowTitle, exePath, args := "") {
    ; Try to activate existing window
    WinActivate, %windowTitle%
    if ErrorLevel {
        ; Window not found, launch program
        if (args != "") {
            Run, %exePath% %args%
        } else {
            Run, %exePath%
        }
    }
}

;#1::  ; Win+1 - Obsidian (with fallback)
;    WinGet, activeProcess, ProcessName, A
;    if (activeProcess = "Obsidian.exe") {
;        Send #1
;    } else {
;        SmartLaunch("ahk_exe Obsidian.exe", "C:\Program Files\Obsidian\Obsidian.exe")
;    }
;return

#1::  ; Win+2 - Fork (with fallback)
    WinGet, activeProcess, ProcessName, A
    if (activeProcess = "Fork.exe") {
        Send #2
    } else {
        SmartLaunch("ahk_exe Fork.exe", "C:\Users\maste\AppData\Local\Fork\current\Fork.exe")
    }
return

#2:: 
    codecksHwnd := WinExist("Codecks ahk_exe zen.exe")
    if (codecksHwnd) {
        if WinActive("ahk_id " codecksHwnd) {
            WinMinimize, ahk_id %codecksHwnd%
        } else {
            WinActivate, ahk_id %codecksHwnd%
        }
    } else {
        Run, "%ZenExe%" "%CodecksUrl%"
    }
return

#3::  ; Win+3 - Rider (with fallback)
    WinGet, activeProcess, ProcessName, A
    if (activeProcess = "rider64.exe") {
        Send #4
    } else {
        SmartLaunch("ahk_exe rider64.exe", "C:\Users\maste\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\JetBrains Toolbox\Rider Release.lnk")
    }
return

; #F1::  ; Win+5 - Unity (with fallback)
;     WinGet, activeProcess, ProcessName, A
;     if (activeProcess = "Unity.exe") {
;         WinMinimize, ahk_exe Unity.exe
;     } else if (ProcessExist("Unity.exe")) {
;         WinActivate, ahk_exe Unity.exe
;     } else {
;         Send #5
;     }
; return

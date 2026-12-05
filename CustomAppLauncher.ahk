#Requires AutoHotkey v2.0
#SingleInstance Force

SetTitleMatchMode 2
DetectHiddenWindows True

zenExe := "C:\Program Files\Zen Browser\zen.exe"
codecksURL := "https://6ilberm.codecks.io/"

SmartLaunch(windowTitle, exePath, args := "") {
    if WinExist(windowTitle) {
        WinActivate
    } else {
        Run(args != "" ? '"' exePath '" ' args : '"' exePath '"')
    }
}

#o:: SmartActivate("ahk_exe Obsidian.exe", "C:\Program Files\Obsidian\Obsidian.exe")

#1:: { ; Win+1 - Fork (with fallback)
    try {
        activeProcess := WinGetProcessName("A")
    } catch {
        activeProcess := ""
    }

    if (activeProcess = "Fork.exe") {
        Send("#2")
    } else {
        SmartLaunch("ahk_exe Fork.exe", "C:\Users\maste\AppData\Local\Fork\current\Fork.exe")
    }
}

#2:: { ; Win+2 - Toggle Codecks in Zen Browser
    codecksHwnd := WinExist("Codecks ahk_exe zen.exe")
    if (codecksHwnd) {
        if WinActive("ahk_id " codecksHwnd) {
            WinMinimize("ahk_id " codecksHwnd)
        } else {
            WinActivate("ahk_id " codecksHwnd)
        }
    } else {
        Run('"' zenExe '" "' codecksURL '"')
    }
}

#3:: { ; Win+3 - Rider (with fallback)
    try {
        activeProcess := WinGetProcessName("A")
    } catch {
        activeProcess := ""
    }

    if (activeProcess = "rider64.exe") {
        Send("#4")
    } else {
        SmartLaunch("ahk_exe rider64.exe", "C:\Users\maste\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\JetBrains Toolbox\Rider Release.lnk")
    }
}
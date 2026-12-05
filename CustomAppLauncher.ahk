#Requires AutoHotkey v2.0
#SingleInstance Force

SetTitleMatchMode 2

zenExe := "C:\ProgramFiles\ZenBrowser\zen.exe"
codecksURL := "https://6ilberm.codecks.io/"

; --- Hotkeys ---

; Win+O - Obsidian
#o::ToggleApp("Obsidian.exe", "C:\Program Files\Obsidian\Obsidian.exe")

; Win+1 - Fork
#1::ToggleApp("Fork.exe", "C:\Users\" . A_UserName . "\AppData\Local\Fork\current\Fork.exe")

; Win+2 - Codecks in Zen Browser (dedicated title-based toggle)
#2::ToggleZenCodecks()

; Win+3 - Rider
#3::ToggleApp("rider64.exe", "C:\Users\" . A_UserName . "\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\JetBrains Toolbox\Rider Release.lnk")


; --- Dedicated Zen/Codecks Handler ---

ToggleZenCodecks()
{
    winTitle := "Codecks ahk_exe zen.exe"
    if WinExist(winTitle)
    {
        if WinActive(winTitle)
            WinMinimize(winTitle)
        else
            WinActivate(winTitle)
    }
    else
    {
        try
            Run('"' . zenExe . '" "' . codecksURL . '"')
        catch
            MsgBox("Error: Could not launch Zen Browser at " . zenExe)
    }
}

; --- Real-Window App Handler (Obsidian, Fork, Rider) ---

ToggleApp(exeName, targetPath)
{
    hwnd := GetMainAppWindow(exeName)
    if (hwnd)
    {
        if WinActive("ahk_id " hwnd)
            WinMinimize("ahk_id " hwnd)
        else
        {
            if (WinGetMinMax("ahk_id " hwnd) = -1) ; -1 means minimized
                WinRestore("ahk_id " hwnd)
            WinActivate("ahk_id " hwnd)
        }
    }
    else if (targetPath != "")
    {
        try
            Run(targetPath)
        catch
            MsgBox("Error: Could not launch " . targetPath)
    }
}

GetMainAppWindow(exeName)
{
    for id in WinGetList("ahk_exe " exeName)
    {
        style := WinGetStyle("ahk_id " id)
        exStyle := WinGetExStyle("ahk_id " id)
        title := WinGetTitle("ahk_id " id)

        ; Must be visible (0x10000000), NOT a background tool window (0x80), and have a title
        if ((style & 0x10000000) && !(exStyle & 0x80) && title != "")
            return id
    }
    return 0
}
#Requires AutoHotkey v2.0
#SingleInstance Force

global bridgePath := 'D:\Tools\TimewBridge.exe'

RemoveToolTip() {
    ToolTip()
}

; Completely silent execution via native Win32 API anonymous pipe (0 console flash)
ExecBridge(args := '') {
    command := Format('"{1}" {2}', bridgePath, args)

    ; Create standard input/output pipes
    DllCall("CreatePipe", "Ptr*", &hRead := 0, "Ptr*", &hWrite := 0, "Ptr", 0, "UInt", 0)
    DllCall("SetHandleInformation", "Ptr", hWrite, "UInt", 1, "UInt", 1)

    ; STARTUPINFO structure
    is64 := A_PtrSize == 8
    si := Buffer(is64 ? 104 : 68, 0)
    NumPut("UInt", is64 ? 104 : 68, si, 0)                  ; cb
    NumPut("UInt", 0x101, si, is64 ? 60 : 44)               ; dwFlags: STARTF_USESTDHANDLES | STARTF_USESHOWWINDOW
    NumPut("UShort", 0, si, is64 ? 64 : 48)                 ; wShowWindow: SW_HIDE
    NumPut("Ptr", hWrite, si, is64 ? 88 : 64)               ; hStdOutput
    NumPut("Ptr", hWrite, si, is64 ? 96 : 68)               ; hStdError

    ; PROCESS_INFORMATION structure
    pi := Buffer(is64 ? 24 : 16, 0)

    ; CREATE_NO_WINDOW = 0x08000000
    if DllCall("CreateProcess", "Ptr", 0, "Str", command, "Ptr", 0, "Ptr", 0, "Int", 1, "UInt", 0x08000000, "Ptr", 0, "Ptr", 0, "Ptr", si, "Ptr", pi) {
        ; Close the write pipe so ReadFile stops when process ends
        DllCall("CloseHandle", "Ptr", hWrite)

        buf := Buffer(4096, 0)
        output := ""
        bytesRead := 0

        while DllCall("ReadFile", "Ptr", hRead, "Ptr", buf, "UInt", 4096, "UInt*", &bytesRead, "Ptr", 0) && bytesRead {
            output .= StrGet(buf, bytesRead, "CP0")
        }

        DllCall("CloseHandle", "Ptr", NumGet(pi, 0, "Ptr"))
        DllCall("CloseHandle", "Ptr", NumGet(pi, is64 ? 8 : 4, "Ptr"))
    } else {
        DllCall("CloseHandle", "Ptr", hWrite)
    }

    DllCall("CloseHandle", "Ptr", hRead)
    return Trim(output)
}

; ------------------------------------------------------------------------------
; Hotkeys
; ------------------------------------------------------------------------------

; Ctrl+F18 - Command Pipe (Displays C#-processed tag sets) //start stop or continue
^+F18:: {
    ; Fetch today's unique tag combinations directly from C#
    todayTags := ExecBridge('today_tags_utility')

    promptMsg := "Today's Logged Tag Sets:`n" . todayTags . "`n`nType command (e.g. 'start code dev', 'continue', 'stop'):"
    ib := InputBox(promptMsg, "Timew Direct Pipe", "w400 h280")

    if (ib.Result != "OK" || Trim(ib.Value) == "")
        return

    result := ExecBridge(Trim(ib.Value))
    ToolTip('Output:`n' . result)
    SetTimer(RemoveToolTip, -4000)
}

; Ctrl+F19 - Continue tracking
^F19:: {
    result := ExecBridge('continue')
    if RegExMatch(result, 'Tracking (.+)', &trackingWhat) {
        ToolTip('Resumed: ' . trackingWhat[1] . '`n`n' . result)
    } else {
        ToolTip(result)
    }
    SetTimer(RemoveToolTip, -3000)
}

; Alt+F17 - Stop tracking
!F17:: {
    result := ExecBridge('stop')
    ToolTip('Stopped Tracking`n' . result)
    SetTimer(RemoveToolTip, -3000)
}

; Ctrl+F20 - Display current status
^F20:: {
    status := ExecBridge('status')
    ToolTip(status)
    SetTimer(RemoveToolTip, -4000)
}

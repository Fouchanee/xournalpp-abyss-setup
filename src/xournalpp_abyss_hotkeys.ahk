; ABYSS // Xournal++ AutoHotkey v2 Bridge
; Window-scoped single-key shortcuts mapped to Alt-free ColorShortcuts Lua chords (<Primary><Shift>...).
; Uses SendEvent + SetKeyDelay for reliable GTK3 event delivery on Windows.
; Never touches Ctrl+1/Ctrl+2 (MouseSpeedToggle) or standalone F11/F12 (Xournal++).
; Debug tip: set DebugMode := true below to display a tooltip on every chord sent.
; Author: Fouchane (https://github.com/fouchanee)

#Requires AutoHotkey v2.0
#SingleInstance Force
SendMode("Event")
SetKeyDelay(20, 20)

; Keyboard layout: "AZERTY" or "QWERTY"
global Layout := "AZERTY"
global TypingMode := false
global DebugMode := false

ShowAbyssTip(msg) {
    ToolTip(msg)
    SetTimer(() => ToolTip(), -1000)
}

SendAbyssChord(key) {
    global DebugMode
    SendEvent("{LCtrl down}{LShift down}" . key . "{LShift up}{LCtrl up}")
    if (DebugMode) {
        ShowAbyssTip("ABYSS Chord: Ctrl+Shift+" . key)
    }
}

; F9 toggles Typing Mode ON/OFF inside Xournal++
#HotIf WinActive("ahk_exe xournalpp.exe")
F9:: {
    global TypingMode
    TypingMode := !TypingMode
    if (TypingMode) {
        ShowAbyssTip("ABYSS: Typing Mode ON (shortcuts paused)")
    } else {
        ShowAbyssTip("ABYSS: Pen Shortcuts ON")
    }
}

; AZERTY left-hand color cluster (Colors 1-8 -> Ctrl+Shift+F1..F8)
#HotIf WinActive("ahk_exe xournalpp.exe") && !TypingMode && (Layout = "AZERTY")
a::SendAbyssChord("{F1}")
z::SendAbyssChord("{F2}")
e::SendAbyssChord("{F3}")
r::SendAbyssChord("{F4}")
q::SendAbyssChord("{F5}")
s::SendAbyssChord("{F6}")
d::SendAbyssChord("{F7}")
f::SendAbyssChord("{F8}")

; QWERTY left-hand color cluster (Colors 1-8 -> Ctrl+Shift+F1..F8)
#HotIf WinActive("ahk_exe xournalpp.exe") && !TypingMode && (Layout = "QWERTY")
q::SendAbyssChord("{F1}")
w::SendAbyssChord("{F2}")
e::SendAbyssChord("{F3}")
r::SendAbyssChord("{F4}")
a::SendAbyssChord("{F5}")
s::SendAbyssChord("{F6}")
d::SendAbyssChord("{F7}")
f::SendAbyssChord("{F8}")

; Shared Zen tools, shapes, and pen thickness shortcuts (physical scan codes for 1/2/3 work on both AZERTY & QWERTY)
#HotIf WinActive("ahk_exe xournalpp.exe") && !TypingMode
c::SendAbyssChord("{F9}")
t:: {
    global TypingMode
    TypingMode := true
    SendAbyssChord("{F10}")
    ShowAbyssTip("ABYSS: Typing Mode ON (press F9 to resume)")
}
x::SendAbyssChord("{F11}")
l::SendAbyssChord("l")
g::SendAbyssChord("g")
b::SendAbyssChord("b")
h::SendAbyssChord("h")
SC002::SendAbyssChord("u")
SC003::SendAbyssChord("i")
SC004::SendAbyssChord("o")

#HotIf

; ABYSS // Xournal++ AutoHotkey v2 Bridge
; Window-scoped single-key shortcuts mapped to hidden ColorShortcuts Lua chords.
; Never touches Ctrl+1/Ctrl+2 (MouseSpeedToggle) or F11/F12 (Xournal++).
; Author: Fouchane (https://github.com/fouchanee)

#Requires AutoHotkey v2.0
#SingleInstance Force

; Keyboard layout: "AZERTY" or "QWERTY"
global Layout := "AZERTY"
global TypingMode := false

ShowAbyssTip(msg) {
    ToolTip(msg)
    SetTimer(() => ToolTip(), -1000)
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

; AZERTY left-hand color cluster (Colors 1-8)
#HotIf WinActive("ahk_exe xournalpp.exe") && !TypingMode && (Layout = "AZERTY")
a::Send("^+!1")
z::Send("^+!2")
e::Send("^+!3")
r::Send("^+!4")
q::Send("^+!5")
s::Send("^+!6")
d::Send("^+!7")
f::Send("^+!8")

; QWERTY left-hand color cluster (Colors 1-8)
#HotIf WinActive("ahk_exe xournalpp.exe") && !TypingMode && (Layout = "QWERTY")
q::Send("^+!1")
w::Send("^+!2")
e::Send("^+!3")
r::Send("^+!4")
a::Send("^+!5")
s::Send("^+!6")
d::Send("^+!7")
f::Send("^+!8")

; Shared Zen tools, shapes, and pen thickness shortcuts
#HotIf WinActive("ahk_exe xournalpp.exe") && !TypingMode
c::Send("^+!c")
t:: {
    global TypingMode
    TypingMode := true
    Send("^+!t")
    ShowAbyssTip("ABYSS: Typing Mode ON (press F9 to resume)")
}
x::Send("^+!x")
l::Send("^+!l")
g::Send("^+!g")
b::Send("^+!b")
h::Send("^+!h")
1::Send("^+!{F1}")
2::Send("^+!{F2}")
3::Send("^+!{F3}")

#HotIf

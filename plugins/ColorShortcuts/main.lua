-- ColorShortcuts for Xournal++ Abyss Setup (AutoHotkey v2 Bridge)
-- Uses hidden internal chords (<Primary><Shift><Alt>...) so OS/GTK menus and Text tool typing never conflict.
-- Author: Fouchane (https://github.com/fouchanee)

local activeTheme = "abyss"

local palettes = {
  abyss = {
    { name = "Abyss: Chalk White",   key = "<Primary><Shift><Alt>1", hex = 0xe6edf3, cb = "color1" },
    { name = "Abyss: Electric Cyan", key = "<Primary><Shift><Alt>2", hex = 0x6ce5ff, cb = "color2" },
    { name = "Abyss: Mint Green",    key = "<Primary><Shift><Alt>3", hex = 0x56f09f, cb = "color3" },
    { name = "Abyss: Warm Gold",     key = "<Primary><Shift><Alt>4", hex = 0xffd479, cb = "color4" },
    { name = "Abyss: Soft Orange",   key = "<Primary><Shift><Alt>5", hex = 0xff9f5a, cb = "color5" },
    { name = "Abyss: Coral Red",     key = "<Primary><Shift><Alt>6", hex = 0xff6b6b, cb = "color6" },
    { name = "Abyss: Soft Purple",   key = "<Primary><Shift><Alt>7", hex = 0xc49bff, cb = "color7" },
    { name = "Abyss: Muted Gray",    key = "<Primary><Shift><Alt>8", hex = 0x6e7681, cb = "color8" }
  },
  light = {
    { name = "Light: Ink Black",     key = "<Primary><Shift><Alt>1", hex = 0x111827, cb = "color1" },
    { name = "Light: Royal Blue",    key = "<Primary><Shift><Alt>2", hex = 0x1d4ed8, cb = "color2" },
    { name = "Light: Emerald Green", key = "<Primary><Shift><Alt>3", hex = 0x059669, cb = "color3" },
    { name = "Light: Amber Gold",    key = "<Primary><Shift><Alt>4", hex = 0xb45309, cb = "color4" },
    { name = "Light: Burnt Orange",  key = "<Primary><Shift><Alt>5", hex = 0xea580c, cb = "color5" },
    { name = "Light: Crimson Red",   key = "<Primary><Shift><Alt>6", hex = 0xdc2626, cb = "color6" },
    { name = "Light: Deep Purple",   key = "<Primary><Shift><Alt>7", hex = 0x7c3aed, cb = "color7" },
    { name = "Light: Slate Gray",    key = "<Primary><Shift><Alt>8", hex = 0x4b5563, cb = "color8" }
  }
}

local zenActions = {
  { name = "Zen: Pen Tool",         key = "<Primary><Shift><Alt>c",  action = "ACTION_TOOL_PEN",          cb = "zenToolPen" },
  { name = "Zen: Text Tool",        key = "<Primary><Shift><Alt>t",  action = "ACTION_TOOL_TEXT",         cb = "zenToolText" },
  { name = "Zen: Select Rect",      key = "<Primary><Shift><Alt>x",  action = "ACTION_TOOL_SELECT_RECT",  cb = "zenToolSelect" },
  { name = "Zen: Line (Ruler)",     key = "<Primary><Shift><Alt>l",  action = "ACTION_RULER",             cb = "zenShapeLine" },
  { name = "Zen: Rectangle",        key = "<Primary><Shift><Alt>g",  action = "ACTION_TOOL_DRAW_RECT",    cb = "zenShapeRect" },
  { name = "Zen: Ellipse",          key = "<Primary><Shift><Alt>b",  action = "ACTION_TOOL_DRAW_ELLIPSE", cb = "zenShapeEllipse" },
  { name = "Zen: Shape Recognizer", key = "<Primary><Shift><Alt>h",  action = "ACTION_SHAPE_RECOGNIZER",  cb = "zenShapeRecog" },
  { name = "Zen: Pen Fine",         key = "<Primary><Shift><Alt>F1", action = "ACTION_SIZE_FINE",         cb = "zenSizeFine" },
  { name = "Zen: Pen Medium",       key = "<Primary><Shift><Alt>F2", action = "ACTION_SIZE_MEDIUM",       cb = "zenSizeMedium" },
  { name = "Zen: Pen Thick",        key = "<Primary><Shift><Alt>F3", action = "ACTION_SIZE_THICK",        cb = "zenSizeThick" }
}

function initUi()
  local colors = palettes[activeTheme] or palettes.abyss
  for _, c in ipairs(colors) do
    _G[c.cb] = function()
      app.changeToolColor({ ["color"] = c.hex, ["selection"] = true })
    end
    app.registerUi({
      ["menu"] = c.name,
      ["callback"] = c.cb,
      ["accelerator"] = c.key
    })
  end

  for _, z in ipairs(zenActions) do
    _G[z.cb] = function()
      app.uiAction({ ["action"] = z.action })
    end
    app.registerUi({
      ["menu"] = z.name,
      ["callback"] = z.cb,
      ["accelerator"] = z.key
    })
  end
end

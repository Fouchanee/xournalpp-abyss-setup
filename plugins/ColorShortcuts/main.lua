-- ColorShortcuts for Xournal++ Abyss Setup (AutoHotkey v2 Bridge)
-- Uses Alt-free internal chords (<Primary><Shift>...) to avoid Windows/GTK3 AltGr conflicts on AZERTY.
-- Author: Fouchane (https://github.com/fouchanee)

local activeTheme = "abyss"

local palettes = {
  abyss = {
    { name = "Abyss: Chalk White",   key = "<Primary><Shift>F1", hex = 0xe6edf3, cb = "color1" },
    { name = "Abyss: Electric Cyan", key = "<Primary><Shift>F2", hex = 0x6ce5ff, cb = "color2" },
    { name = "Abyss: Mint Green",    key = "<Primary><Shift>F3", hex = 0x56f09f, cb = "color3" },
    { name = "Abyss: Warm Gold",     key = "<Primary><Shift>F4", hex = 0xffd479, cb = "color4" },
    { name = "Abyss: Soft Orange",   key = "<Primary><Shift>F5", hex = 0xff9f5a, cb = "color5" },
    { name = "Abyss: Coral Red",     key = "<Primary><Shift>F6", hex = 0xff6b6b, cb = "color6" },
    { name = "Abyss: Soft Purple",   key = "<Primary><Shift>F7", hex = 0xc49bff, cb = "color7" },
    { name = "Abyss: Muted Gray",    key = "<Primary><Shift>F8", hex = 0x6e7681, cb = "color8" }
  },
  light = {
    { name = "Light: Ink Black",     key = "<Primary><Shift>F1", hex = 0x111827, cb = "color1" },
    { name = "Light: Royal Blue",    key = "<Primary><Shift>F2", hex = 0x1d4ed8, cb = "color2" },
    { name = "Light: Emerald Green", key = "<Primary><Shift>F3", hex = 0x059669, cb = "color3" },
    { name = "Light: Amber Gold",    key = "<Primary><Shift>F4", hex = 0xb45309, cb = "color4" },
    { name = "Light: Burnt Orange",  key = "<Primary><Shift>F5", hex = 0xea580c, cb = "color5" },
    { name = "Light: Crimson Red",   key = "<Primary><Shift>F6", hex = 0xdc2626, cb = "color6" },
    { name = "Light: Deep Purple",   key = "<Primary><Shift>F7", hex = 0x7c3aed, cb = "color7" },
    { name = "Light: Slate Gray",    key = "<Primary><Shift>F8", hex = 0x4b5563, cb = "color8" }
  }
}

local drawingTypes = {
  "tool-draw-line",
  "tool-draw-rectangle",
  "tool-draw-ellipse",
  "tool-draw-arrow",
  "tool-draw-double-arrow",
  "tool-draw-coordinate-system",
  "tool-draw-spline",
  "tool-draw-shape-recognizer"
}

local function clearAllDrawingTypes(exceptAction)
  if type(app.changeActionState) ~= "function" then
    return
  end
  for _, act in ipairs(drawingTypes) do
    if act ~= exceptAction then
      pcall(app.changeActionState, act, false)
    end
  end
end

local function selectCleanPen()
  clearAllDrawingTypes()
  if type(app.changeActionState) == "function" and app.C and app.C.Tool_pen then
    pcall(app.changeActionState, "select-tool", app.C.Tool_pen)
  else
    app.uiAction({ ["action"] = "ACTION_TOOL_PEN" })
  end
end

local function toggleShapeModifier(stateAction, fallbackAction)
  if type(app.changeActionState) == "function" and type(app.getActionState) == "function" then
    local isActive = false
    local ok, val = pcall(app.getActionState, stateAction)
    if ok and val == true then
      isActive = true
    end
    clearAllDrawingTypes(stateAction)
    if app.C and app.C.Tool_pen then
      pcall(app.changeActionState, "select-tool", app.C.Tool_pen)
    end
    pcall(app.changeActionState, stateAction, not isActive)
  else
    app.uiAction({ ["action"] = fallbackAction })
  end
end

local zenActions = {
  { name = "Zen: Pen Tool",         key = "<Primary><Shift>F9",  fn = selectCleanPen,                                                                               cb = "zenToolPen" },
  { name = "Zen: Text Tool",        key = "<Primary><Shift>F10", action = "ACTION_TOOL_TEXT",                                                                     cb = "zenToolText" },
  { name = "Zen: Select Rect",      key = "<Primary><Shift>F11", action = "ACTION_TOOL_SELECT_RECT",                                                              cb = "zenToolSelect" },
  { name = "Zen: Line (Ruler)",     key = "<Primary><Shift>l",   fn = function() toggleShapeModifier("tool-draw-line", "ACTION_RULER") end,                         cb = "zenShapeLine" },
  { name = "Zen: Rectangle",        key = "<Primary><Shift>g",   fn = function() toggleShapeModifier("tool-draw-rectangle", "ACTION_TOOL_DRAW_RECT") end,           cb = "zenShapeRect" },
  { name = "Zen: Ellipse",          key = "<Primary><Shift>b",   fn = function() toggleShapeModifier("tool-draw-ellipse", "ACTION_TOOL_DRAW_ELLIPSE") end,          cb = "zenShapeEllipse" },
  { name = "Zen: Shape Recognizer", key = "<Primary><Shift>h",   fn = function() toggleShapeModifier("tool-draw-shape-recognizer", "ACTION_SHAPE_RECOGNIZER") end,  cb = "zenShapeRecog" },
  { name = "Zen: Pen Fine",         key = "<Primary><Shift>u",   action = "ACTION_SIZE_FINE",                                                                     cb = "zenSizeFine" },
  { name = "Zen: Pen Medium",       key = "<Primary><Shift>i",   action = "ACTION_SIZE_MEDIUM",                                                                   cb = "zenSizeMedium" },
  { name = "Zen: Pen Thick",        key = "<Primary><Shift>o",   action = "ACTION_SIZE_THICK",                                                                    cb = "zenSizeThick" }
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
    if z.fn then
      _G[z.cb] = z.fn
    else
      _G[z.cb] = function()
        app.uiAction({ ["action"] = z.action })
      end
    end
    app.registerUi({
      ["menu"] = z.name,
      ["callback"] = z.cb,
      ["accelerator"] = z.key
    })
  end
end

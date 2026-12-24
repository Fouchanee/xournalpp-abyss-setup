-- ColorShortcuts (QWERTY) for Xournal++ Abyss Setup (Windows 7 Legacy)
-- Conflict-free left-hand <Alt> color cluster + Zen tool/shape/thickness shortcuts
-- Author: Fouchane (https://github.com/fouchanee)

local colors = {
  { name = "Abyss Chalk White",   key = "<Alt>q", hex = 0xe6edf3, cb = "color1" },
  { name = "Abyss Electric Cyan", key = "<Alt>w", hex = 0x6ce5ff, cb = "color2" },
  { name = "Abyss Mint Green",    key = "<Alt>e", hex = 0x56f09f, cb = "color3" },
  { name = "Abyss Warm Gold",     key = "<Alt>r", hex = 0xffd479, cb = "color4" },
  { name = "Abyss Soft Orange",   key = "<Alt>a", hex = 0xff9f5a, cb = "color5" },
  { name = "Abyss Coral Red",     key = "<Alt>s", hex = 0xff6b6b, cb = "color6" },
  { name = "Abyss Soft Purple",   key = "<Alt>d", hex = 0xc49bff, cb = "color7" },
  { name = "Abyss Muted Gray",    key = "<Alt>f", hex = 0x6e7681, cb = "color8" }
}

local zenActions = {
  { name = "Zen: Pen Tool",            key = "<Alt>c", action = "ACTION_TOOL_PEN",           cb = "zenToolPen" },
  { name = "Zen: Text Tool",           key = "<Alt>t", action = "ACTION_TOOL_TEXT",          cb = "zenToolText" },
  { name = "Zen: Select Rect",         key = "<Alt>x", action = "ACTION_TOOL_SELECT_RECT",   cb = "zenToolSelect" },
  { name = "Zen: Line (Ruler)",        key = "<Alt>l", action = "ACTION_RULER",              cb = "zenShapeLine" },
  { name = "Zen: Rectangle",           key = "<Alt>g", action = "ACTION_TOOL_DRAW_RECT",     cb = "zenShapeRect" },
  { name = "Zen: Ellipse",             key = "<Alt>b", action = "ACTION_TOOL_DRAW_ELLIPSE",  cb = "zenShapeEllipse" },
  { name = "Zen: Shape Recognizer",    key = "<Alt>h", action = "ACTION_SHAPE_RECOGNIZER",   cb = "zenShapeRecog" },
  { name = "Zen: Pen Fine",            key = "<Alt>1", action = "ACTION_SIZE_FINE",          cb = "zenSizeFine" },
  { name = "Zen: Pen Medium",          key = "<Alt>2", action = "ACTION_SIZE_MEDIUM",        cb = "zenSizeMedium" },
  { name = "Zen: Pen Thick",           key = "<Alt>3", action = "ACTION_SIZE_THICK",         cb = "zenSizeThick" }
}

function initUi()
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

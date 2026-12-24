-- ColorShortcuts (QWERTY + Alt) for Xournal++
-- Dracula Color Palette quick-switching shortcuts (Text-tool safe)
-- Author: Fouchane (https://github.com/fouchanee)

local colors = {
  { name = "Dracula White",   key = "<Alt>1", hex = 0xf8f8f2, cb = "colorWhite" },
  { name = "Dracula Cyan",    key = "<Alt>2", hex = 0x8be9fd, cb = "colorCyan" },
  { name = "Dracula Yellow",  key = "<Alt>3", hex = 0xf1fa8c, cb = "colorYellow" },
  { name = "Dracula Green",   key = "<Alt>4", hex = 0x50fa7b, cb = "colorGreen" },
  { name = "Dracula Orange",  key = "<Alt>5", hex = 0xffb86c, cb = "colorOrange" },
  { name = "Dracula Pink",    key = "<Alt>6", hex = 0xff79c6, cb = "colorPink" },
  { name = "Dracula Purple",  key = "<Alt>7", hex = 0xbd93f9, cb = "colorPurple" },
  { name = "Dracula Red",     key = "<Alt>8", hex = 0xff5555, cb = "colorRed" },
  { name = "Dracula Comment", key = "<Alt>9", hex = 0x6272a4, cb = "colorComment" }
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
end

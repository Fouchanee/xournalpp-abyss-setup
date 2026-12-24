-- ColorShortcuts (QWERTY) for Xournal++
-- Dracula Color Palette quick-switching shortcuts
-- Author: Fouchane (https://github.com/fouchanee)

local colors = {
  { name = "Dracula White",   key = "1", hex = 0xf8f8f2, cb = "colorWhite" },
  { name = "Dracula Cyan",    key = "2", hex = 0x8be9fd, cb = "colorCyan" },
  { name = "Dracula Yellow",  key = "3", hex = 0xf1fa8c, cb = "colorYellow" },
  { name = "Dracula Green",   key = "4", hex = 0x50fa7b, cb = "colorGreen" },
  { name = "Dracula Orange",  key = "5", hex = 0xffb86c, cb = "colorOrange" },
  { name = "Dracula Pink",    key = "6", hex = 0xff79c6, cb = "colorPink" },
  { name = "Dracula Purple",  key = "7", hex = 0xbd93f9, cb = "colorPurple" },
  { name = "Dracula Red",     key = "8", hex = 0xff5555, cb = "colorRed" },
  { name = "Dracula Comment", key = "9", hex = 0x6272a4, cb = "colorComment" }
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

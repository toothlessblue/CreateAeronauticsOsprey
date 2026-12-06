local UIElement = require('UI.UIElement')

---@class UITextElement: UIElement
---@field background ccTweaked.colors.color
---@field foreground ccTweaked.colors.color
---@field text string
---@field window ccTweaked.Window
local UITextElement = {}
UITextElement.__index = UITextElement

function UITextElement.new(ui_main, x, y, width, height)
    local self = setmetatable(UIElement.new(ui_main, x, y, width, height), UITextElement)

    self.background = colors.black
    self.foreground = colors.white
    self.text = ''
    self.window = window.create(self.ui_main.monitor, self.x, self.y, self.width, self.height)

    return self
end

---@param text string
function UITextElement:setText(text)
    self.text = text
end

function UITextElement:draw()
    UIElement.draw(self)

    self.window.setBackgroundColor(colors.black)
    self.window.clear()
    self.window.setBackgroundColor(self.background)
    self.window.setTextColor(self.foreground)
    self.window.write(self.text)
end

return UITextElement

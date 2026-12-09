local UIElement = require('../common/UI/UIElement')

---@class UITextElement: UIElement
---@field background ccTweaked.colors.color
---@field foreground ccTweaked.colors.color
---@field text string
---@field window ccTweaked.Window
local UITextElement = {}
UITextElement.__index = UITextElement
setmetatable(UITextElement, UIElement)

---@param ui_main UIMain
---@param x number
---@param y number
---@param width number
---@param height number
function UITextElement.new(ui_main, x, y, width, height)
    local parent = UIElement.new(ui_main, x, y, width, height)
    local self = setmetatable(parent, UITextElement)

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

    if not self.visible then
        return
    end

    self.window.setBackgroundColor(self.background)
    self.window.clear()
    self.window.setCursorPos(1, 1)
    self.window.setTextColor(self.foreground)
    self.window.write(self.text)
end

return UITextElement

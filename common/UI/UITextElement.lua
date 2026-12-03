local UIElement = require('UI.UIElement')

---@class UITextElement
local UITextElement = {}
UITextElement.__index = UITextElement

function UITextElement.new()
    local self = UIElement.new()
    setmetatable(self, UITextElement)

    return self
end

---@param text string
function UITextElement:setText(text)

end

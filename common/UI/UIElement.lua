---@class UIElement
---@field x number
---@field y number
---@field width number
---@field height number
---@field ui_main UIMain
local UIElement = {}
UIElement.__index = UIElement

---@param ui_main UIMain
---@param x number
---@param y number
---@param width number
---@param height number
function UIElement.new(ui_main, x, y, width, height)
    local self = setmetatable({}, UIElement)

    self.ui_main = ui_main
    self.x = x
    self.y = y
    self.width = width
    self.height = height

    return self
end

function UIElement:draw() end

function UIElement:onTouch() end

---@param keycode number
function UIElement:onKey(keycode) end

---@param keycode number
function UIElement:onKeyUp(keycode) end

---@param has_focus boolean
function UIElement:onFocus(has_focus) end

function UIElement:captureKeyEvents()
    return false
end

---@param x number
---@param y number
function UIElement:isWithinBounds(x, y)
    local edge_x = self.x + self.width
    local edge_y = self.y + self.height

    return x >= self.x and y >= self.y and x <= edge_x and y <= edge_y
end

return UIElement

---@class UIElement
---@field x number
---@field y number
---@field width number
---@field height number
local UIElement = {}
UIElement.__index = UIElement

---@param x number
---@param y number
---@param width number
---@param height number
function UIElement.new(x, y, width, height)
    local self = setmetatable({}, UIElement)

    self.x = x
    self.y = y
    self.width = width
    self.height = height

    return self
end

function UIElement:draw()

end

function UIElement:onClick()

end

function UIElement:onKey()

end

---@param has_focus boolean
function UIElement:onFocus(has_focus)

end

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

---@class UIElement
---@field x number
---@field y number
---@field width number
---@field height number
---@field ui_main UIMain
---@field on_touch_callbacks function[]
---@field has_focus boolean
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

    self.on_touch_callbacks = {}

    self.has_focus = false

    return self
end

function UIElement:draw() end

function UIElement:onTouch()
    for i = 1, #self.on_touch_callbacks do
        self.on_touch_callbacks[i]()
    end
end

---@param keycode number
function UIElement:onKey(keycode) end

---@param keycode number
function UIElement:onKeyUp(keycode) end

---@param has_focus boolean
function UIElement:onFocus(has_focus)
    self.has_focus = has_focus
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

return UIElement

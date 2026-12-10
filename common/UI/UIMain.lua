local InputConsumer = require('input_consumer')

---@class UIMain: InputConsumer
---@field monitor_id string
---@field monitor ccTweaked.peripheral.Monitor
---@field elements UIElement[]
---@field focused UIElement
local UIMain = {}
UIMain.__index = UIMain
setmetatable(UIMain, InputConsumer)

---@param monitor_id string
---@param input_manager InputManager
---@return UIMain
function UIMain.new(monitor_id, input_manager)
    local parent = InputConsumer.new(input_manager)
    local self = setmetatable(parent, UIMain)

    self.monitor_id = monitor_id
    self.monitor = peripheral.wrap(monitor_id) --[[@as ccTweaked.peripheral.Monitor]]
    self.elements = {}
    self.focused = nil

    self.monitor.setTextScale(1)
    self.monitor.clear()

    return self --[[@as UIMain]]
end

---@param x number
---@param y number
function UIMain:onTouch(x, y)
    for i = #self.elements, 1, -1 do
        local element = self.elements[i]
        if element.visible and element:isWithinBounds(x, y) then
            element:onTouch()
            return -- only touch the topmost element
        end
    end
end

function UIMain:setFocused(element)
    if self.focused ~= nil then
        self.focused:onFocus(false)
    end

    self.focused = element

    if element ~= nil then
        element:onFocus(true)
    end
end

function UIMain:getTouchEventHandler()
    local me = self

    return function(event_data)
        local _, monitor_id, x, y = table.unpack(event_data)

        if monitor_id ~= self.monitor_id then
            return
        end

        me:onTouch(x, y)
    end
end

function UIMain:draw()
    self.monitor.clear()

    for i = 1, #self.elements do
        self.elements[i]:draw()
    end
end

function UIMain:onKey(keycode)
    InputConsumer.onKey(self, keycode)

    if self.focused ~= nil then
        self.focused:onKey(keycode)
    end
end

function UIMain:onKeyUp(keycode)
    InputConsumer.onKeyUp(self, keycode)

    if self.focused ~= nil then
        self.focused:onKeyUp(keycode)
    end
end

function UIMain:addElement(element)
    table.insert(self.elements, element)
end

return UIMain

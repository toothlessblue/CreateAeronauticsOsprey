---@class InputManager
---@field pressed_keys {number: boolean}
---@field consumer InputConsumer
---@field default_consumer InputConsumer
local InputManager = {}
InputManager.__index = InputManager

function InputManager.new()
    local self = setmetatable({}, InputManager)

    self.pressed_keys = {}
    self.consumer = nil
    self.default_consumer = nil

    return self
end

---@param keycode number
function InputManager:isKeyPressed(keycode)
    return self.pressed_keys[keycode] ~= nil
end

---@return function
function InputManager:getKeyEventHandler()
    local me = self
    return function(event_data)
        local _, key = table.unpack(event_data)
        me.pressed_keys[key] = true

        if me.consumer then
            me.consumer:onKey(key)
        end
    end
end

---@return function
function InputManager:getKeyUpEventHandler()
    local me = self
    return function(event_data)
        local _, key = table.unpack(event_data)
        me.pressed_keys[key] = nil

        if me.consumer then
            me.consumer:onKeyUp(key)
        end
    end
end

---@param consumer InputConsumer
function InputManager:setConsumer(consumer)
    self.consumer = consumer
end

---@param consumer InputConsumer
function InputManager:setDefaultConsumer(consumer)
    self.default_consumer = consumer
end

function InputManager:activateDefaultConsumer()
    self.consumer = self.default_consumer
end

return InputManager

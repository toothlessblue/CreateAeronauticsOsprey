---@class InputManager
---@field pressed_keys {number: boolean}
---@field consumer InputConsumer
local InputManager = {}
InputManager.__index = InputManager

function InputManager.new()
    local self = setmetatable({}, InputManager)

    self.pressed_keys = {}
    self.consumer = nil

    return self
end

---@param keycode number
function InputManager:isKeyPressed(keycode)
    return self.pressed_keys[keycode] ~= nil
end

---@return function
function InputManager:getKeyEventHandler()
    return function(event_data)
        local _, key = table.unpack(event_data)
        self.pressed_keys[key] = true

        if self.consumer then
            self.consumer:onKey(key)
        end
    end
end

---@return function
function InputManager:getKeyUpEventHandler()
    return function(event_data)
        local _, key = table.unpack(event_data)
        self.pressed_keys[key] = nil

        if self.consumer then
            self.consumer:onKeyUp(key)
        end
    end
end

---@param consumer InputConsumer
function InputManager:setConsumer(consumer)
    self.consumer = consumer
end

return InputManager

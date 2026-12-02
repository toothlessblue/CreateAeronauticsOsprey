---@class InputManager
---@field pressed_keys {number: boolean}
local InputManager = {}
InputManager.__index = InputManager

function InputManager.new()
    local self = setmetatable({}, InputManager)

    self.pressed_keys = {}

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
    end
end

---@return function
function InputManager:getKeyUpEventHandler()
    local me = self
    return function(event_data)
        local _, key = table.unpack(event_data)
        me.pressed_keys[key] = nil
    end
end

return InputManager

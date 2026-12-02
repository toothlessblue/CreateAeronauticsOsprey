---@class InputManager
---@field pressed_keys {number: boolean}
local InputManager = {}
InputManager.__index = InputManager

function InputManager.new()
    local self = setmetatable({}, InputManager)

    return self
end

---@param keycode number
function InputManager:isKeyPressed(keycode)
    return self.pressed_keys[keycode] ~= nil
end

---@param event_data [string, number]
function InputManager:keyEventHandler(event_data)
    local _, key = table.unpack(event_data)
    self.pressed_keys[key] = true
end

---@param event_data [string, number]
function InputManager:keyUpEventHandler(event_data)
    local _, key = table.unpack(event_data)
    self.pressed_keys[key] = nil
end

return InputManager

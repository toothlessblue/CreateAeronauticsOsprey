---@class InputConsumer
---@field input_manager InputManager
local InputConsumer = {}
InputConsumer.__index = InputConsumer

---@param input_manager InputManager
function InputConsumer.new(input_manager)
    local self = setmetatable({}, InputConsumer)

    self.input_manager = input_manager

    return self
end

---@param keycode number
function InputConsumer:onKey(keycode) end

---@param keycode number
function InputConsumer:onKeyUp(keycode) end

function InputConsumer:isKeyPressed(keycode)
    if not self:isActive() then
        return false
    end

    return self.input_manager:isKeyPressed(keycode)
end

function InputConsumer:isActive()
    return self.input_manager.consumer == self
end

function InputConsumer:activateInput()
    self.input_manager:setConsumer(self)
end

return InputConsumer

---@class PIDController
---@field kp number
---@field ki number
---@field kd number
---@field set_point number
---@field fi number
---@field fapp number
---@field last_error number[]
---@field last_value number
---@field current_value number
---@field maximum_fi number
---@field minimum_fi number
---@field error_steps number
---@field input_rounding number | nil
local PIDController = {}
PIDController.__index = PIDController

function PIDController.new(kp, ki, kd)
    local new = setmetatable({}, PIDController)

    new.kp = kp
    new.ki = ki
    new.kd = kd
    new.set_point = 0
    new.fi = 0
    new.fapp = 0
    new.last_error = {0}
    new.last_value = 0
    new.current_value = 0
    new.maximum_fi = ki * 3.0
    new.minimum_fi = -new.maximum_fi

    new.error_steps = 3

    new.input_rounding = nil

    return new
end

function PIDController:setPoint(value)
    self.set_point = value
end

function PIDController:tick(actual_value)
    if self.input_rounding ~= nil then
        actual_value = math.floor(actual_value * self.input_rounding) / self.input_rounding
    end

    self.current_value = actual_value
    local v_error = self.set_point - actual_value

    local error_velocity = v_error - self.last_error[1]
    table.insert(self.last_error, v_error)
    if #self.last_error > self.error_steps then
        table.remove(self.last_error, 1)
    end

    local fp = v_error * self.kp

    self.fi = math.clamp(self.minimum_fi, self.maximum_fi, self.fi + (v_error * self.ki))

    local fd = self.kd * error_velocity / (#self.last_error * 0.2) -- number of ticks since error recording * time between ticks in seconds

    self.fapp = fp + self.fi + fd

    return fp, self.fi, fd
end

function PIDController:getOutput()
    return self.fapp
end

return PIDController

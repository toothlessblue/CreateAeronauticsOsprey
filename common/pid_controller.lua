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
    new.last_error = 0
    new.last_value = 0

    return new
end

function PIDController:setPoint(value)
    self.set_point = value
end

function PIDController:tick(actual_value)
    local v_error = self.set_point - actual_value

    local error_velocity = v_error - self.last_error
    self.last_error = v_error

    local fp = v_error * self.kp

    self.fi = self.fi + (v_error * self.ki)

    local fd = self.kd * error_velocity / 0.05 -- 0.05 = time between ticks in seconds


    self.fapp = fp + self.fi + fd

    return fp, self.fi, fd
end

function PIDController:getOutput()
    return self.fapp
end

return PIDController

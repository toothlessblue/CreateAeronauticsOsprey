local Subsystem = require('subsystem')

---@class RotorSubsystem: Subsystem
---@field last_target_angle number
---@field last_propeller_speed number
local RotorSubsystem = {}
RotorSubsystem.__index = RotorSubsystem
setmetatable(RotorSubsystem, Subsystem)

function RotorSubsystem.new(config, modem, id, criticality)
    local parent = Subsystem.new(config, modem, id, criticality)
    local self = setmetatable(parent, RotorSubsystem)

    self.last_target_angle = 0
    self.last_propeller_speed = 0

    return self
end

function RotorSubsystem:setTargetAngle(target)
    if self.modem_channel == nil then
        return
    end

    self.last_target_angle = target
    if self.ready and self.modem_channel then
        self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, {
            call = 'setTargetAngle',
            target = target,
        })
    end
end

function RotorSubsystem:setPropellerSpeed(speed)
    if self.modem_channel == nil then
        return
    end

    self.last_propeller_speed = speed
    self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, {
        call = 'setPropellerSpeed',
        speed = speed,
    })
end

return RotorSubsystem

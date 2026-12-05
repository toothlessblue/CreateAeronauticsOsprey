local subsystem_class = require('subsystem')

---@class RotorSubsystem
local rotor_subsystem = {}
rotor_subsystem.__index = rotor_subsystem
setmetatable(rotor_subsystem, subsystem_class)

function rotor_subsystem.new(config, modem, id, criticality)
    local self = subsystem_class.new(config, modem, id, criticality)
    setmetatable(self, rotor_subsystem)

    return self
end

function rotor_subsystem:setTargetAngle(target)
    if self.modem_channel == nil then
        return
    end

    if self.ready and self.modem_channel then
        self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, {
            call = 'setTargetAngle',
            target = target,
        })
    end
end

function rotor_subsystem:setPropellerSpeed(speed)
    if self.modem_channel == nil then
        return
    end

    self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, {
        call = 'setPropellerSpeed',
        speed = speed,
    })
end

return rotor_subsystem

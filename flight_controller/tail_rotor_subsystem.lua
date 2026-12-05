local subsystem_class = require('subsystem')

---@class TailRotorSubsystem
local tail_rotor_subsystem = {}
tail_rotor_subsystem.__index = tail_rotor_subsystem
setmetatable(tail_rotor_subsystem, subsystem_class)

function tail_rotor_subsystem.new(config, modem, id, criticality)
    local self = subsystem_class.new(config, modem, id, criticality)
    setmetatable(self, tail_rotor_subsystem)

    return self
end

function tail_rotor_subsystem:setPropellerSpeed(speed)
    if self.modem_channel == nil then
        return
    end

    self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, {
        call = 'setPropellerSpeed',
        speed = speed,
    })
end

return tail_rotor_subsystem

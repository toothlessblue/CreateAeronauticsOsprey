local FlightMode = require('flight_modes.flight_mode')

---@class FlightModeOff: FlightMode
---@field rotor_left RotorSubsystem
---@field rotor_right RotorSubsystem
---@field tail_rotor TailRotorSubsystem
local FlightModeOff = {}
FlightModeOff.__index = FlightModeOff
setmetatable(FlightModeOff, FlightMode)

function FlightModeOff.new(subsystem_manager, sensor_cluster)
    local parent = FlightMode.new(subsystem_manager, sensor_cluster)
    local self = setmetatable(parent, FlightModeOff)

    self.rotor_left = subsystem_manager:get('rotor-left')
    self.rotor_right = subsystem_manager:get('rotor-right')
    self.tail_rotor = subsystem_manager:get('tail-rotor')

    return self
end

function FlightModeOff:tick(input_consumer)
    FlightMode.tick(self, input_consumer)

    self.rotor_left:setPropellerSpeed(0)
    self.rotor_left:setTargetAngle(0)
    self.rotor_right:setPropellerSpeed(0)
    self.rotor_right:setTargetAngle(0)
    self.tail_rotor:setPropellerSpeed(0)

    -- additional sleep time on top of the default tick time, because the system isn't doing anything
    sleep(1)
end

return FlightModeOff

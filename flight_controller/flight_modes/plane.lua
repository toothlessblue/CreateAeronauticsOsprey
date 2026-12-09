local FlightMode = require('flight_modes.flight_mode')

---@class FlightModePlane: FlightMode
local FlightModePlane = {}
FlightModePlane.__index = FlightModePlane
setmetatable(FlightModePlane, FlightMode)

function FlightModePlane.new(subsystem_manager, sensor_cluster)
    local parent = FlightMode.new(subsystem_manager, sensor_cluster)
    local self = setmetatable(parent, FlightModePlane)

    return self
end

function FlightModePlane:tick(input_consumer)
    FlightMode.tick(self, input_consumer)

    -- additional sleep time on top of the default tick time, because the system isn't doing anything
    sleep(1)
end

return FlightModePlane

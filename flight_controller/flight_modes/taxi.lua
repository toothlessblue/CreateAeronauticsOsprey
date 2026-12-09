local FlightMode = require('flight_modes.flight_mode')

---@class FlightModeTaxi: FlightMode
local FlightModeTaxi = {}
FlightModeTaxi.__index = FlightModeTaxi
setmetatable(FlightModeTaxi, FlightMode)

function FlightModeTaxi.new(subsystem_manager, sensor_cluster)
    local parent = FlightMode.new(subsystem_manager, sensor_cluster)
    local self = setmetatable(parent, FlightModeTaxi)

    return self
end

function FlightModeTaxi:tick(input_consumer)
    FlightMode.tick(self, input_consumer)

    -- additional sleep time on top of the default tick time, because the system isn't doing anything
    sleep(1)
end

return FlightModeTaxi

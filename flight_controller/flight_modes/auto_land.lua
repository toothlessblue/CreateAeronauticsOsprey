local FlightMode = require('flight_modes.flight_mode')
local FlightModeHover = require('flight_modes.hover')

---@class FlightModeAutoLand: FlightModeHover
local FlightModeAutoLand = {}
FlightModeAutoLand.__index = FlightModeAutoLand
setmetatable(FlightModeHover, FlightModeHover)

function FlightModeAutoLand.new(subsystem_manager, sensor_cluster)
    local parent = FlightModeHover.new(subsystem_manager, sensor_cluster)
    local self = setmetatable(parent, FlightModeAutoLand)

    return self
end

function FlightModeAutoLand:onActivate()
    FlightMode.onActivate(self)
    self.altitude_pid.setPoint(self.sensor_cluster.altitude.getHeight())
end

---@param input_consumer InputConsumer
function FlightModeAutoLand:tick(input_consumer)
    FlightMode.tick(self, input_consumer)

    self:hoverTick()

    local yProximity = self.sensor_cluster.proximity.getY()
    if yProximity ~= nil and yProximity < 4 then
        -- TODO we are 2 blocks off the ground, switch flight mode to off
    else
        self.altitude_pid:setPoint(self.altitude_pid.set_point - 1)
    end
end

return FlightModeAutoLand

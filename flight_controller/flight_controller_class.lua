---@class FlightController
---@field subsystem_manager SubsystemManager
---@field sensor_cluster table
---@field input_consumer InputConsumer
---@field flight_mode FlightMode
local FlightController = {}
FlightController.__index = FlightController

---@param subsystem_manager SubsystemManager
---@param sensor_cluster table
---@param input_consumer InputConsumer
---@return FlightController
function FlightController.new(subsystem_manager, sensor_cluster, input_consumer)
    local self = setmetatable({}, FlightController)

    self.subsystem_manager = subsystem_manager
    self.sensor_cluster = sensor_cluster
    self.input_consumer = input_consumer

    self.flight_mode = nil

    return self
end

function FlightController:setFlightMode(flight_mode)
    if self.flight_mode ~= nil then
        self.flight_mode:onDeactivate()
    end
    self.flight_mode = flight_mode
    self.flight_mode:onActivate()
end

function FlightController:getControlLoop()
    local me = self

    return function()
        while true do
            if me.subsystem_manager:getCriticalityStatus() > 1 then
                break
            end
            sleep(0.1)
        end

        print('System criticality > 1')

        while true do
            sleep(0.2)

            if me.flight_mode ~= nil then
                me.flight_mode:tick(me.input_consumer)
            end
        end
    end
end

return FlightController

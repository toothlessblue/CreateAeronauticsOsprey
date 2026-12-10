---@class FlightMode
---@field subsystem_manager SubsystemManager
---@field input_manager InputManager
---@field sensor_cluster table
local FlightMode = {}
FlightMode.__index = FlightMode

---@param subsystem_manager SubsystemManager
---@param input_manager InputManager
---@param sensor_cluster table
function FlightMode.new(subsystem_manager, sensor_cluster)
    local self = setmetatable({}, FlightMode)

    self.subsystem_manager = subsystem_manager
    self.sensor_cluster = sensor_cluster

    return self
end

---@param input_consumer InputConsumer
function FlightMode:tick(input_consumer) end

function FlightMode:onActivate() end

function FlightMode:onDeactivate() end

function FlightMode:getTargetASL()
    return nil
end

function FlightMode:setTargetASL(ASL)
end

return FlightMode

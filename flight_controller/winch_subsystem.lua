local warn = require('../common/warn')
local subsystem_class = require('subsystem')

---@class WinchSubsystem: Subsystem
---@field sensor_cluster table
---@field target_altitude number
---@field target_length number
local WinchSubsystem = {}
WinchSubsystem.__index = WinchSubsystem
setmetatable(WinchSubsystem, subsystem_class)

function WinchSubsystem.new(config, modem, id, criticality, sensor_cluster)
    local parent = subsystem_class.new(config, modem, id, criticality)
    local self = setmetatable(parent, WinchSubsystem)

    self.sensor_cluster = sensor_cluster
    self.target_altitude = nil
    self.target_length = 0

    return self
end

function WinchSubsystem:setTargetLength(length)
    self.target_length = length

    if self.modem_channel == nil then
        return
    end

    self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, {
        call = 'setTargetLength',
        length = length,
    })
end

function WinchSubsystem:unsetTargetAltitude()
    self.target_altitude = nil
end

function WinchSubsystem:setTargetAltitude(altitude)
    self.target_altitude = altitude
end

function WinchSubsystem:getControlLoop()
    return function()
        while true do
            sleep(1)

            if self.target_altitude ~= nil then
                local current_altitude = self.sensor_cluster.altitude.getHeight()
                local target_length = math.max(0, current_altitude - self.target_altitude)

                self:setTargetLength(target_length)
            end
        end
    end
end

function WinchSubsystem:inUse()
    return self.target_length > 0 and self.target_altitude == nil
end

return WinchSubsystem

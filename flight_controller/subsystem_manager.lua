local constants = require('constants')
local criticality = require('../common/criticality_enum')
local table_map = require('../common/table_map')

---@class SubsystemManager
---@field config table
---@field modem ccTweaked.peripheral.WiredModem
---@field subsystems table
local SubsystemManager = {}
SubsystemManager.__index = SubsystemManager

---@param config table
---@param modem ccTweaked.peripheral.WiredModem
function SubsystemManager.new(config, modem)
    local self = setmetatable({}, SubsystemManager)

    self.config = config
    self.modem = modem
    self.subsystems = {}

    return self
end

---@param id string
function SubsystemManager:get(id)
    return self.subsystems[id]
end

---@param subsystem Subsystem
function SubsystemManager:addSubsystem(subsystem)
    if self.subsystems[subsystem.id] then
        error(string.format('Tried to add a subsystem with clashing ID: %s', subsystem.id))
    end

    self.subsystems[subsystem.id] = subsystem
    print('Added subsystem', subsystem.id)
end

function SubsystemManager:broadcastIdentifyPing()
    self.modem.transmit(constants.modem_broadcast_channel, self.config.unique_modem_channel, {
        call = 'identify',
    })
end

---@return function[]
function SubsystemManager:getIdentifyReplyHandlers()
    return table_map(self.subsystems, function(_, v)
        return v:getTimerHandler()
    end)
end

---@return function[]
function SubsystemManager:getTimerHandlers()
    return table_map(self.subsystems, function(_, v)
        return v:getTimerHandler()
    end)
end

---@return number
function SubsystemManager:getCriticalityStatus()
    local status = criticality.NON_CRITICAL

    for i = 1, #self.subsystems do
        local s = self.subsystems[i]
        if not s.ready then
            status = math.min(status, s.criticality)
        end
    end

    return status
end

function SubsystemManager:managementLoop()
    local me = self
    return function()
        print('Beginning subsystem management loop')

        while true do
            sleep(5)
            me:broadcastIdentifyPing()
        end
    end
end

return SubsystemManager

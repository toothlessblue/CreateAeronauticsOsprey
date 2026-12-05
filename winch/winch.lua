local table_map = require('../common/table_map')
local rpm_lookup_table = require('../common/rpm_lookup_table')
local debug_monitor = require('../common/debug_monitor')
debug_monitor.setScale(0.5)

---@class Winch
---@field config any
---@field rope_winch any -- Wrapped winch peripheral
---@field analog_transmissions any[]
---@field target_length number
---@field gearshift_relay ccTweaked.peripheral.RedstoneRelay
---@field max_speed number
local Winch = {}
Winch.__index = Winch

function Winch.new(config)
    local self = setmetatable({}, Winch)

    self.config = config
    self.rope_winch = peripheral.wrap(config['rope_winch_name']) --[[@as any]]
    self.analog_transmissions = table_map(config['analog_transmission_names'], function(_, v)
        return peripheral.wrap(v)
    end)
    self.target_length = 0
    self.gearshift_relay = peripheral.wrap(config['gearshift_relay_name']) --[[@as any]]
    self.max_speed = 0.5

    return self
end

function Winch:getLength()
    return self.rope_winch.getLength()
end

---@param target number
function Winch:setTargetLength(target)
    self.target_length = target
end

---@return number, number
function Winch:getLengthBounds()
    return self.rope_winch.getMinLength(), self.rope_winch.getMaxLength()
end

function Winch:getControlLoop()
    local me = self

    return function()
        while true do
            sleep(0.1)

            local distance = me.target_length - me:getLength()
            local dist_abs = math.abs(distance)
            local max_speed_at_distance = 20
            local speed_value = math.min(self.max_speed, 1 - (1 - (dist_abs / max_speed_at_distance)) ^ 0.8)
            local settings = rpm_lookup_table(speed_value)

            me.analog_transmissions[1].setSignal(settings.at1)
            me.analog_transmissions[2].setSignal(settings.at2)

            me.gearshift_relay.setOutput(me.config['redstone_relay_output'], distance > 0)

            debug_monitor.writeLine(string.format('Cur: %f', me:getLength()), 1)
            debug_monitor.writeLine(string.format('Tar: %f', me.target_length), 2)
            debug_monitor.writeLine(string.format('Dis: %f', dist_abs), 3)
        end
    end
end

return Winch

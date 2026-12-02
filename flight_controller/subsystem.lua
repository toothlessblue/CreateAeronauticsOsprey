---@class Subsystem
---@field modem ccTweaked.peripheral.WiredModem
---@field id string
---@field config table
---@field criticality number
---@field ready boolean
---@field modem_channel number
---@field unready_timer number
---@field computer_id string
---@field computer_peripheral ccTweaked.peripheral.Computer
local Subsystem = {}
Subsystem.__index = Subsystem

function Subsystem.new(config, modem, id, criticality)
    local self = setmetatable({}, Subsystem)

    self.modem = modem
    self.config = config
    self.id = id
    self.criticality = criticality
    self.ready = false
    self.modem_channel = nil
    self.unready_timer = nil
    self.computer_id = nil
    self.computer_peripheral = nil

    return self
end

---@return function
function Subsystem:getIdentifyHandler()
    local me = self

    return function(payload, reply_channel)
        if payload.id ~= me.id then
            return
        end

        if not me.ready then
            os.queueEvent('Subsystem_ready', self)
        end

        me.modem_channel = reply_channel
        me.ready = true
        me.computer_id = payload.computer_id

        if me.computer_peripheral == nil and me.computer_id ~= nil then
            me.computer_peripheral = peripheral.wrap(me.computer_id) --[[@as ccTweaked.peripheral.Computer]]
        end

        if self.unready_timer then
            os.cancelTimer(self.unready_timer)
        end

        me.unready_timer = os.startTimer(10)
    end
end

function Subsystem:checkComputerOn()
    if self.computer_peripheral == nil then
        return
    end

    if not self.computer_peripheral.isOn() then
        self.computer_peripheral.turnOn()
    else
        print(
            string.format(
                'Subsystem %s %s is on but subsystem unresponsive, may require reboot, pilot intervention required',
                self.id,
                self.computer_id
            )
        )
    end

    self.unready_timer = os.startTimer(10)
end

---@return function
function Subsystem:getTimerHandler()
    return function(event_data)
        local _, timer_id = table.unpack(event_data)
        if timer_id ~= self.unready_timer then
            return
        end

        if self.ready then
            os.queueEvent('Subsystem_unready', self)
        end

        self.ready = false
        self:checkComputerOn()
    end
end

return Subsystem

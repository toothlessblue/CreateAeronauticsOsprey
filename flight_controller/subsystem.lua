local subsystem = {}
subsystem.__index = subsystem

function subsystem.new(config, modem, id, criticality)
    local self = setmetatable({}, subsystem)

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

function subsystem:getIdentifyHandler()
    local me = self

    return function(payload, reply_channel)
        if payload.id ~= me.id then
            return
        end

        if not me.ready then
            os.queueEvent('subsystem_ready', self)
        end

        me.modem_channel = reply_channel
        me.ready = true
        me.computer_id = payload.computer_id

        if me.computer_peripheral == nil and me.computer_id ~= nil then
            me.computer_peripheral = peripheral.wrap(me.computer_id)
        end

        if self.unready_timer then
            os.cancelTimer(self.unready_timer)
        end

        me.unready_timer = os.startTimer(10)
    end
end

function subsystem:checkComputerOn()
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

function subsystem:sendIdentifyPacket()
    if self.modem_channel == nil then
        return
    end

    self.modem.transmit(self.modem_channel, self.config.unique_modem_channel, { call = 'identify' })
end

function subsystem:getTimerHandler()
    return function(event_data)
        local _, timer_id = table.unpack(event_data)
        if timer_id ~= self.unready_timer then
            return
        end

        if self.ready then
            os.queueEvent('subsystem_unready', self)
        end

        self.ready = false
        self:checkComputerOn()
    end
end

return subsystem

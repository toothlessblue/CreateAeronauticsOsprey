local table_map = require('../common/table_map')
local rpm_lookup_table = require('../common/rpm_lookup_table')

local TAU = math.pi * 2.0

local function getSignedAngleDistance(from, to)
    return math.fmod((to - from + 9.4247766), TAU) - math.pi
end

local function radToDeg(rad)
    return rad * 57.2957877856
end

return function(config, debug_monitor)
    local gearshift_relay = peripheral.wrap(config['gearshift_relay_name'])
    local swivel_bearing = peripheral.wrap(config['swivel_bearing_name'])
    local swivel_transmissions = table_map(config['swivel_transmission_names'], function(_, v)
        return peripheral.wrap(v)
    end)
    local propeller_transmissions = table_map(config['propeller_transmission_names'], function(_, v)
        return peripheral.wrap(v)
    end)

    if gearshift_relay == nil then
        error('Failed to get gearshift relay peripheral! Please delete rotor_config.table and reconfigure.')
    end

    if swivel_bearing == nil then
        error('Failed to get swivel gearing peripheral! Please delete rotor_config.table and reconfigure.')
    end

    if swivel_transmissions == nil or #swivel_transmissions ~= 2 then
        error('Failed to get analog transmission peripherals! Please delete rotor_config.table and reconfigure.')
    end

    local function setSwivelTransmissionSignal(value)
        local settings = rpm_lookup_table(value)
        swivel_transmissions[1].setSignal(settings.at1)
        swivel_transmissions[2].setSignal(settings.at2)

        return settings.at1, settings.at2
    end

    local function setPropellerTransmissionSignal(value)
        if value < 0 then
            value = 0
        end

        local settings = rpm_lookup_table(value)
        propeller_transmissions[1].setSignal(settings.at1)
        propeller_transmissions[2].setSignal(settings.at2)

        return settings.at1, settings.at2
    end

    local function setGearshift(value)
        gearshift_relay.setOutput(config['redstone_relay_output'], value)
    end

    local function getCurrentAngle()
        local angle = swivel_bearing.getTargetAngleRad()
        if angle < 0 then
            angle = angle + TAU
        end

        return angle
    end

    return {
        current = 0,
        distance = 0,
        speed_value = 0,
        gearshift_value = 0,
        st1 = 0,
        st2 = 0,
        target_angle = 0,

        pt1 = 0,
        pt2 = 0,
        propeller_speed = 0,

        getSideAdjustedTarget = function(self)
            local sign = config['rotor_side'] == 'left' and 1 or -1
            return self.target_angle * sign
        end,

        loop = function(self)
            setSwivelTransmissionSignal(0)

            while true do
                self.current = getCurrentAngle()
                self.distance = getSignedAngleDistance(self.current, self:getSideAdjustedTarget())
                local dist_abs = math.abs(self.distance)
                self.speed_value = 1 - (1 - (dist_abs / math.pi)) ^ 0.8
                self.gearshift_value = self.distance > 0

                setGearshift(self.gearshift_value)
                self.st1, self.st2 = setSwivelTransmissionSignal(self.speed_value)
                self.pt1, self.pt2 = setPropellerTransmissionSignal(self.propeller_speed)

                debug_monitor.writeLine(string.format('Cur.Ang: %f', radToDeg(self.current)), 2)
                debug_monitor.writeLine(string.format('Tar.Ang: %f', radToDeg(self.target_angle)), 3)
                debug_monitor.writeLine(string.format('Dis.Ang: %f', radToDeg(self.distance)), 4)
                debug_monitor.writeLine(string.format('Tar.Vel: %f', self.speed_value), 5)
                debug_monitor.writeLine(string.format('G.shift: %s', tostring(self.gearshift_value)), 6)
                debug_monitor.writeLine(string.format('ST1/ST2: %d/%d', self.st1, self.st2), 7)
                debug_monitor.writeLine(string.format('PT1/PT2: %d/%d', self.pt1, self.pt2), 8)
                debug_monitor.writeLine(string.format('Prop.S: %f', self.propeller_speed), 9)

                sleep(0.05)
            end
        end,
    }
end

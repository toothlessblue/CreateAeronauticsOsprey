local table_map = require('table_map')
local rpm_lookup_table = require('rpm_lookup_table')

local TAU = math.pi * 2.0

local function getSignedAngleDistance(from, to)
    return math.fmod((to - from + 9.4247766), TAU) - math.pi
end

local function degToRad(deg)
    return deg * 0.01745329
end

local function radToDeg(rad)
    return rad * 57.2957877856
end

return function(config, debug_monitor)
    local gearshift_relay = peripheral.wrap(config['gearshift_relay_name'])
    local swivel_bearing = peripheral.wrap(config['swivel_bearing_name'])
    local analog_transmissions = table_map(config['analog_transmission_names'], function(k, v)
        return peripheral.wrap(v)
    end)

    if gearshift_relay == nil then
        error('Failed to get gearshift relay peripheral! Please delete rotor_config.table and reconfigure.')
    end

    if swivel_bearing == nil then
        error('Failed to get swivel gearing peripheral! Please delete rotor_config.table and reconfigure.')
    end

    if analog_transmissions == nil or #analog_transmissions < 2 then
        error('Failed to get analog transmission peripherals! Please delete rotor_config.table and reconfigure.')
    end

    local target_angle = 0 

    local function setTransmissionSignal(value)
        local settings = rpm_lookup_table(value)
        analog_transmissions[1].setSignal(settings.at1)
        analog_transmissions[2].setSignal(settings.at2)

        return settings.at1, settings.at2
    end

    local function setGearshift(value)
        gearshift_relay.setOutput(config['redstone_relay_output'], value)
    end

    local function setClutch(value)
        clutch_relay.setOutput(config['redstone_relay_output'], value)
    end

    local function getCurrentAngle()
        local angle = swivel_bearing.getTargetAngleRad()
        if angle < 0 then
            angle = angle + TAU
        end

        return angle
    end

    return {
        loop = function()
            setTransmissionSignal(0)

            while true do
                local current = getCurrentAngle()
                local distance = getSignedAngleDistance(current, target_angle)
                local dist_abs = math.abs(distance)
                local speed_value = 1 - math.pow(1.0 - (dist_abs / math.pi), 0.8)
                local gearshift_value = distance < 0

                setGearshift(gearshift_value)
                local at1, at2 = setTransmissionSignal(speed_value)

                debug_monitor.writeLine(string.format('Cur.Ang: %f', radToDeg(current)), 2)
                debug_monitor.writeLine(string.format('Tar.Ang: %f', radToDeg(target_angle)), 3)
                debug_monitor.writeLine(string.format('Dis.Ang: %f', radToDeg(distance)), 4)
                debug_monitor.writeLine(string.format('Tar.Vel: %f', speed_value), 5)
                debug_monitor.writeLine(string.format('G.shift: %s', tostring(gearshift_value)), 6)
                debug_monitor.writeLine(string.format('T1/T2: %d/%d', at1, at2), 7)

                sleep(0.05)
            end
        end,

        target_angle = {
            get = function()
                return target_angle
            end,

            set = function(value) 
                target_angle = value
            end
        }
    }
end

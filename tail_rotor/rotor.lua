local table_map = require('../common/table_map')

return function(config, debug_monitor)
    local rpm_lookup_table = require('../common/rpm_lookup_table')
    local gearshift_relay = peripheral.wrap(config['gearshift_relay_name'])
    local analog_transmissions = table_map(config['analog_transmission_names'], function(_, v)
        return peripheral.wrap(v)
    end)

    return {
        setSpeed = function(speed)
            local settings = rpm_lookup_table(math.abs(speed))
            analog_transmissions[1].setSignal(settings.at1)
            analog_transmissions[2].setSignal(settings.at2)

            debug_monitor.writeLine(string.format('AT1/AT2: %d/%d', settings.at1, settings.at2), 1)
            debug_monitor.writeLine(string.format('Prop.S: %f', speed), 2)

            gearshift_relay.setOutput(config['redstone_relay_output'], speed < 0)
        end,
    }
end

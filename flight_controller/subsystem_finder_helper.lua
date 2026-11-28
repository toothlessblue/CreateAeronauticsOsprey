local constants = require('constants')
local pull_modem_with_timeout = require('../common/pull_modem_with_timeout')

return function(modem, config)
    local expected_subsystem_count = 3

    local computer_peripherals = table.pack(peripheral.find('computer'))

    for k, v in pairs(computer_peripherals) do
        if k ~= 'n' then
            if not v.isOn() then
                v.turnOn()
            end
        end
    end

    local found = {}
    local found_count = 0
    local retries_left = 3
    local timeout = 1

    while retries_left > 0 and found_count < 3 do
        modem.transmit(constants.modem_broadcast_channel, config.unique_modem_channel, { call = 'identify' })

        repeat
            local event_data = pull_modem_with_timeout(timeout)

            if event_data == nil then
                retries_left = retries_left - 1
                print(string.format('Got no response after %d seconds, retrying %d more times', timeout, retries_left))
            else
                local event, side, channel, reply_channel, payload, distance = table.unpack(event_data)

                if found[payload.id] == nil then
                    print(string.format('Got subsystem %s', payload.id))
                    found[payload.id] = reply_channel
                    found_count = found_count + 1
                end

                if found_count == expected_subsystem_count then
                    break
                end
            end
        until event_data == nil
    end

    if retries_left == 0 and found_count < expected_subsystem_count then
        error('Failed to find all subsystems')
    end

    config['subsystems'] = found
end

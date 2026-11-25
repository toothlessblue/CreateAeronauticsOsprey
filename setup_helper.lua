local find = require('table_find')

local function getPeripheralType(config, type_name, key)
    local p = peripheral.find('analog_transmission')

    if p == nil then
        error(string.format('Failed to find an %s peripheral', type_name))
    end

    config[key] = peripheral.getName(p)
    print(string.format('Got %s', type_name))
end

local function getRedstoneRelays(config, expect)
    local relays = { peripheral.find('redstone_relay') }

    if #expect ~= #relays then
        error(string.format('Got unexpected number of relays, found %d, expected %d', #relays, #expect))
    end

    config['redstone_relay_output'] = 'top'
    print('Redstone relay output side set to "top" (must be manually changed if you wish)')

    print()
    print('Operator required for redstone relay setup.')

    for pi, pv in pairs(relays) do

        local entered_purpose_i

        if #expect == 1 then
            entered_purpose = expect[1]
        else
            print()
            print(string.format('Turning on %s, please externally check the rotor from the outside and enter the number of the activated component.', peripheral.getName(pv)))
            pv.setOutput(config['redstone_relay_output'], true)

            for wpi, purpose in pairs(expect) do
                print(tostring(wpi) .. '. ' .. purpose)
            end

            write('# ')
            entered_purpose_i = tonumber(read())

            if entered_purpose_i == nil or entered_purpose_i < 1 or entered_purpose_i > #expect then
                error('Entered invalid number!')
            end

            pv.setOutput(config['redstone_relay_output'], false)
        end

        config[string.format('%s_relay_name', expect[entered_purpose_i])] = peripheral.getName(pv)
        table.remove(expect, entered_purpose_i)
    end
end

return function(filepath)
    print('First time setup.')
    local config = {}

    getPeripheralType(config, 'analog_transmission', 'analog_transmission_name')
    getPeripheralType(config, 'swivel_bearing', 'swivel_bearing_name')
    getRedstoneRelays(config, {
        'clutch',
        'gearshift',
    })

    print()
    print('Successfully completed rotor setup!')
    print('Ensure you set up the opposite rotor.')

    return config
end

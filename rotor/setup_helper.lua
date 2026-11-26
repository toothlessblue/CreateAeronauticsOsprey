local find = require('table_find')

local function getPeripheralType(config, type_name, key)
    local p = peripheral.find(type_name)

    if p == nil then
        error(string.format('Failed to find an %s peripheral', type_name))
    end

    config[key] = peripheral.getName(p)
    print(string.format('Got %s', type_name))
end

local function getAllPeripheralsOfType(config, type_name, key)
    local ps = {peripheral.find(type_name)}

    if #ps == 0 then
        error(string.format('Failed to find an %s peripheral', type_name))
    end

    local names = {}

    for k,v in pairs(ps) do
        table.insert(names, peripheral.getName(v))
    end

    config[key] = names

    print(string.format('Got %d %s', #ps, type_name))
end

local function getRedstoneRelays(config, expect)
    local relays = { peripheral.find('redstone_relay') }

    if #expect ~= #relays then
        error(string.format('Got unexpected number of relays, found %d, expected %d', #relays, #expect))
    end

    config['redstone_relay_output'] = 'top'
    print('Redstone relay output side set to "top" (must be manually changed if you wish)')

    for pi, pv in pairs(relays) do
        local entered_purpose_i

        if #expect == 1 then
            entered_purpose_i = 1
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

local function getRotorSide(config)
    print()
    print('Which side of the aircraft is this rotor on?')
    print('1. Left')
    print('2. Right')
    write('# ')
    local side = tonumber(read())
    
    if side == 1 then
        config['rotor_side'] = 'left'
    elseif side == 2 then
        config['rotor_side'] = 'right'
    else
        error('Invalid side entered, must be either 1 or 2')
    end

    print('Got rotor position.')
end

return function(filepath)
    print('First time setup.')
    local config = {}

    getAllPeripheralsOfType(config, 'analog_transmission', 'analog_transmission_names')
    getPeripheralType(config, 'swivel_bearing', 'swivel_bearing_name')
    getRedstoneRelays(config, {
        'gearshift'
    })
    getRotorSide(config)

    print()
    print('Successfully completed rotor setup!')
    print('Ensure you set up the opposite rotor.')

    return config
end

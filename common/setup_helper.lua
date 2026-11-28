local table_map = require('../common/table_map')

return {
    getPeripheralType = function(config, type_name, key)
        local p = peripheral.find(type_name)

        if p == nil then
            error(string.format('Failed to find an %s peripheral', type_name))
        end

        config[key] = peripheral.getName(p)
        print(string.format('Got %s', type_name))
    end,

    getNPeripheralsOfType = function(config, n, type_name, key, purpose)
        print()
        print(string.format('Getting %d %s peripherals for %s', n, type_name, purpose))

        local peripherals = table.pack(peripheral.find(type_name))

        if #peripherals == n then
            config[key] = table_map(peripherals, function(_, v)
                return peripheral.getName(v)
            end)
            return
        end

        local chosen_names = {}

        for _ = 1, n do
            for pi, p in pairs(peripherals) do
                if type(pi) == 'number' then
                    print(string.format('%d. %s', pi, peripheral.getName(p)))
                end
            end

            write('# ')
            local selected = tonumber(read())
            table.insert(chosen_names, peripheral.getName(peripherals[selected]))
        end

        if n > 1 then
            config[key] = chosen_names
        else
            config[key] = chosen_names[1]
        end
    end,

    getMappedPeripheralsOfType = function(config, expected_count, type_name, mapper)
        local peripherals = table.pack(peripheral.find(type_name))

        if #peripherals ~= expected_count then
            error(
                string.format(
                    'Got unexpected number of %s (got %d, expected %d)',
                    type_name,
                    #peripherals,
                    expected_count
                )
            )
        end

        for k,p in pairs(peripherals) do
            if k ~= 'n' then
                local key, value = mapper(p)
                if key ~= nil then
                    config[key] = value
                end
            end
        end
    end,

    getRedstoneRelays = function(config, expect, activation_side)
        local relays = { peripheral.find('redstone_relay') }

        if #expect ~= #relays then
            error(string.format('Got unexpected number of relays, found %d, expected %d', #relays, #expect))
        end

        config['redstone_relay_output'] = activation_side
        print(string.format('Redstone relay output side set to "%s"', activation_side))
        print('(Custom activation_side per relay not implemented, nor multi side)')

        for _, pv in pairs(relays) do
            local entered_purpose_i

            if #expect == 1 then
                entered_purpose_i = 1
            else
                print()
                print(
                    string.format(
                        'Turning on %s, please externally check the rotor from the outside and enter the number of the activated component.',
                        peripheral.getName(pv)
                    )
                )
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
    end,

    getString = function(config, key, options, question)
        print()
        print(question)
        for i, v in pairs(options) do
            print(string.format('%d. %s', i, v))
        end
        write('# ')
        local choice = tonumber(read())

        if choice > #options or choice < 1 then
            error('Invalid side entered, must be either 1 or 2')
        end

        config[key] = options[choice]
    end,

    getNumber = function(config, key, question)
        print()
        print(question)
        write('# ')

        local choice = tonumber(read())

        if choice == nil then
            error('Entered invalid number as answer to question "' .. question .. '"')
        end

        config[key] = choice
    end,
}

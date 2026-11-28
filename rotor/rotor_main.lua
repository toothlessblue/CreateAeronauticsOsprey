require('../common/save_load_table')
local constants = require('constants')
local debug_monitor = require('../common/debug_monitor')

local modem = peripheral.wrap('bottom')
if modem == nil then error('Failed to get bottom modem') end

debug_monitor.setScale(0.5)
debug_monitor.writeLine('Hello world!', 1)

if not fs.exists(constants.config_filepath) then
    local setup_helper = require('../common/setup_helper')

    print('First time setup.')
    local config = {}

    setup_helper.getNPeripheralsOfType(config, 2, 'analog_transmission', 'swivel_transmission_names', 'angle control')
    setup_helper.getNPeripheralsOfType(config, 2, 'analog_transmission', 'propeller_transmission_names', 'speed control')
    setup_helper.getPeripheralType(config, 'swivel_bearing', 'swivel_bearing_name')
    setup_helper.getRedstoneRelays(config, {
        'gearshift',
    }, 'top')
    setup_helper.getString(config, 'rotor_side', {'left', 'right'}, 'Which side is the rotor on?')
    setup_helper.getNumber(config, 'unique_modem_channel', 'Enter a modem channel that will be unique to this computer.')

    print()
    print('Successfully completed rotor setup!')

    table.save(config, constants.config_filepath)
end

local config = table.load(constants.config_filepath)
require('../common/create_startup_entry')

modem.open(constants.modem_broadcast_channel)
modem.open(config.unique_modem_channel)

local rotor = require('rotor_control_loop')(config, debug_monitor)
local handlers = require('rotor_event_handlers')(config, rotor, modem)
local event_handler = require('../common/event_handler')(handlers)

print('Beginning control loop')
parallel.waitForAll(function()
    rotor:loop()
end, event_handler)

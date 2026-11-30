local constants = require('constants')
local debug_monitor = require('../common/debug_monitor')
debug_monitor.setScale(0.5)
local modem = peripheral.wrap('bottom')
if modem == nil then
    error('Failed to get bottom modem')
end
modem.open(constants.modem_broadcast_channel)

require('../common/save_load_table')

print('Running tail rotor')

if not fs.exists(constants.config_filepath) then
    local setup_helper = require('../common/setup_helper')
    local config = {}

    setup_helper.getNPeripheralsOfType(
        config,
        2,
        'analog_transmission',
        'analog_transmission_names',
        'tail rotor speed'
    )
    setup_helper.getRedstoneRelays(config, {
        'gearshift',
    }, 'left')
    setup_helper.getNumber(
        config,
        'unique_modem_channel',
        'Enter a modem channel that will be unique to this computer.'
    )

    table.save(config, constants.config_filepath)
end

require('../common/create_startup_entry')

local config = table.load(constants.config_filepath)

modem.open(config.unique_modem_channel)

local rotor = require('rotor')(config, debug_monitor)
local event_handlers = require('event_handlers')(config, rotor, modem)
local event_handler = require('../common/event_handler')(event_handlers)

rotor.setSpeed(0)

parallel.waitForAll(event_handler)

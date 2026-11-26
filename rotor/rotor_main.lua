local ROTOR_CONFIG_FILEPATH = 'rotor_config.table'
local modem = peripheral.wrap('bottom')
modem.open(1)

require('save_load_table')
local debug_monitor = require('debug_monitor')

debug_monitor.setScale(0.5)
debug_monitor.writeLine('Hello world!', 1)

if not fs.exists(ROTOR_CONFIG_FILEPATH) then
    local new_config = require('setup_helper')(ROTOR_CONFIG_FILEPATH)
    table.save(new_config, ROTOR_CONFIG_FILEPATH)
end

local config = table.load(ROTOR_CONFIG_FILEPATH)

local rotor = require('rotor_control_loop')(config, debug_monitor)
local event_handler = require('rotor_event_handler')(config, rotor, modem)

print('Beginning control loop')
parallel.waitForAll(rotor.loop, event_handler.loop)

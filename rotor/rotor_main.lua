require('../common/save_load_table')
local constants = require('constants')
local debug_monitor = require('debug_monitor')

local modem = peripheral.wrap('bottom')
if modem == nil then error('Failed to get bottom modem') end
modem.open(constants.modem_channel)

debug_monitor.setScale(0.5)
debug_monitor.writeLine('Hello world!', 1)

if not fs.exists(constants.config_filepath) then
    local new_config = require('setup_helper')(constants.config_filepath)
    table.save(new_config, constants.config_filepath)
end

local config = table.load(constants.config_filepath)

local rotor = require('rotor_control_loop')(config, debug_monitor)
local handlers = require('rotor_event_handlers')(config, rotor, modem)
local event_handler = require('../common/event_handler')(handlers)

print('Beginning control loop')
parallel.waitForAll(function()
    rotor:loop()
end, event_handler)

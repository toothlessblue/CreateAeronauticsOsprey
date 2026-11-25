local ROTOR_CONFIG_FILEPATH = 'rotor_config.table'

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
local event_handler = require('rotor_event_handler')(config, rotor)

local test_target = 0
local function testTargetSetting()
    while true do
        test_target = math.fmod(test_target + (math.pi / 1.0), math.pi * 2.0)
        rotor.target_angle.set(test_target)
        sleep(3)
    end
end

print('Beginning control loop')
parallel.waitForAll(rotor.loop, event_handler.loop, testTargetSetting)

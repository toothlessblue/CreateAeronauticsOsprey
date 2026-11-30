require('../common/save_load_table')
local GraphDrawer = require('../common/graph_drawer')
local constants = require('constants')
local criticality = require('../common/criticality_enum')
local subsystem_class = require('subsystem')
local rotor_subsystem_class = require('rotor_subsystem')
local tail_rotor_subsystem_class = require('tail_rotor_subsystem')

local modem = peripheral.wrap('left')
if modem == nil then
    error('Failed to get left modem')
end
modem.open(constants.modem_broadcast_channel)

if not fs.exists(constants.config_filepath) then
    local setup_helper = require('../common/setup_helper')
    local config = {}

    setup_helper.getPeripheralType(config, 'gimbal_sensor', 'gimbal_sensor_name')
    setup_helper.getPeripheralType(config, 'monitor', 'monitor_name')
    setup_helper.getPeripheralType(config, 'create:fluid_tank', 'fluid_tank_name')
    setup_helper.getPeripheralType(config, 'altitude_sensor', 'altitude_sensor_name')
    setup_helper.getMappedPeripheralsOfType(config, 3, 'velocity_sensor', function(p)
        return string.format('velocity_sensor_%s_name', p.getAxis()), peripheral.getName(p)
    end)
    setup_helper.getNPeripheralsOfType(
        config,
        1,
        'optical_sensor',
        'forward_optical_sensor_name',
        'front facing optical sensor'
    )
    setup_helper.getNPeripheralsOfType(
        config,
        1,
        'optical_sensor',
        'down_optical_sensor_name',
        'down facing optical sensor'
    )
    setup_helper.getNumber(
        config,
        'unique_modem_channel',
        'Enter a modem channel that will be unique to this computer.'
    )

    table.save(config, constants.config_filepath)
end

local computers = table.pack(peripheral.find('computer'))

for k, v in pairs(computers) do
    if k ~= 'n' then
        if not v.isOn() then
            v.turnOn()
        end
    end
end

local config = table.load(constants.config_filepath)
modem.open(config['unique_modem_channel'])

local subsystem_manager = require('subsystem_manager')(config, modem)

local rotorLeft = rotor_subsystem_class.new(config, modem, 'rotor-left', criticality.CRITICAL)
local rotorRight = rotor_subsystem_class.new(config, modem, 'rotor-right', criticality.CRITICAL)
local tailRotor = tail_rotor_subsystem_class.new(config, modem, 'tail-rotor', criticality.SUB_CRITICAL)
local winch = subsystem_class.new(config, modem, 'winch', criticality.NON_CRITICAL)

subsystem_manager:addSubsystem(rotorLeft)
subsystem_manager:addSubsystem(rotorRight)
subsystem_manager:addSubsystem(tailRotor)
subsystem_manager:addSubsystem(winch)
subsystem_manager:broadcastIdentifyPing()

local event_handlers = require('event_handlers')(subsystem_manager)

local graph_data = {
    {
        color = colors.blue,
        data = {},
    },
    {
        color = colors.purple,
        data = {},
    },
    {
        color = colors.green,
        data = {},
    },
    {
        color = colors.brown,
        data = {},
    },
    {
        color = colors.white,
        data = {}
    },
    {
        color = colors.red,
        data = {}
    },
    {
        color = colors.yellow,
        data = {}
    }
}

local pitch_pid_graph = GraphDrawer.new(peripheral.wrap(config['monitor_name']))

pitch_pid_graph:setData(graph_data)

local flight_control_loop = require('flight_control_loop')(config, rotorLeft, rotorRight, tailRotor, pitch_pid_graph)

parallel.waitForAll(subsystem_manager:loop(), require('../common/event_handler')(event_handlers), flight_control_loop, pitch_pid_graph:drawLoop(0.1))

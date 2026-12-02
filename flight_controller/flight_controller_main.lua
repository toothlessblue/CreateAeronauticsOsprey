require('../common/save_load_table')
require('../common/math_clamp')
local GraphDrawer = require('../common/graph_drawer')
local constants = require('constants')
local criticality = require('../common/criticality_enum')
local subsystem_class = require('subsystem')
local SubsystemManager = require('subsystem_manager')
local RotorSubsystem = require('rotor_subsystem')
local TailRotorSubsystem = require('tail_rotor_subsystem')
local InputManager = require('input_manager')

local config = require('get_or_create_config')
local sensor_cluster = require('sensor_cluster')(config)

local modem = peripheral.wrap('left') --[[@as ccTweaked.peripheral.WiredModem]]
if modem == nil then
    error('Failed to wrap left peripheral (got none, expected wired modem)')
end

modem.open(constants.modem_broadcast_channel)
modem.open(config['unique_modem_channel'])

local rotorLeft = RotorSubsystem.new(config, modem, 'rotor-left', criticality.CRITICAL)
local rotorRight = RotorSubsystem.new(config, modem, 'rotor-right', criticality.CRITICAL)
local tailRotor = TailRotorSubsystem.new(config, modem, 'tail-rotor', criticality.SUB_CRITICAL)
local winch = subsystem_class.new(config, modem, 'winch', criticality.NON_CRITICAL)

local subsystem_manager = SubsystemManager.new(config, modem)
subsystem_manager:addSubsystem(rotorLeft)
subsystem_manager:addSubsystem(rotorRight)
subsystem_manager:addSubsystem(tailRotor)
subsystem_manager:addSubsystem(winch)

local input_manager = InputManager.new()

local event_handlers = require('event_handlers')(subsystem_manager, input_manager)

local pid_graph = GraphDrawer.new(peripheral.wrap(config['monitor_name']))
pid_graph:setData({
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
        data = {},
    },
    {
        color = colors.red,
        data = {},
    },
    {
        color = colors.yellow,
        data = {},
    },
})


local flight_control_loop = require('flight_control_loop')(subsystem_manager, pid_graph, sensor_cluster, input_manager)

parallel.waitForAll(
    subsystem_manager:managementLoop(),
    require('../common/event_handler')(event_handlers),
    flight_control_loop,
    pid_graph:drawLoop(0.1)
)

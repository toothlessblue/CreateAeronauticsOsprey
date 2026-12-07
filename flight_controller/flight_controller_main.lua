require('../common/save_load_table')
require('../common/math_clamp')
local constants = require('constants')
local criticality = require('../common/criticality_enum')
local SubsystemManager = require('subsystem_manager')
local RotorSubsystem = require('rotor_subsystem')
local TailRotorSubsystem = require('tail_rotor_subsystem')
local WinchSubsystem = require('winch_subsystem')
local InputManager = require('input_manager')
local InputConsumer = require('input_consumer')

local config = require('setup')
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
local winch = WinchSubsystem.new(config, modem, 'winch', criticality.NON_CRITICAL, sensor_cluster)

local subsystem_manager = SubsystemManager.new(config, modem)
subsystem_manager:addSubsystem(rotorLeft)
subsystem_manager:addSubsystem(rotorRight)
subsystem_manager:addSubsystem(tailRotor)
subsystem_manager:addSubsystem(winch)

local input_manager = InputManager.new()

local flight_input_consumer = InputConsumer.new(input_manager)
input_manager:setDefaultConsumer(flight_input_consumer)
flight_input_consumer:activateInput()

local event_handlers = require('event_handlers')(subsystem_manager, input_manager)

local flight_control_loop = require('flight_control_loop')(subsystem_manager, sensor_cluster, flight_input_consumer)

parallel.waitForAll(
    subsystem_manager:managementLoop(),
    require('../common/event_handler')(event_handlers),
    flight_control_loop,
    winch:getControlLoop()
)

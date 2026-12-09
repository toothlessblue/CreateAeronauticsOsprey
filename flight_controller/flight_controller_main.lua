require('../common/save_load_table')
require('../common/math_clamp')
local warn = require('../common/warn')
local constants = require('constants')
local criticality = require('../common/criticality_enum')
local SubsystemManager = require('subsystem_manager')
local RotorSubsystem = require('rotor_subsystem')
local TailRotorSubsystem = require('tail_rotor_subsystem')
local WinchSubsystem = require('winch_subsystem')
local InputManager = require('input_manager')
local InputConsumer = require('input_consumer')
local UITextElement = require('../common/UI/UITextElement')
local UIMain = require('../common/UI/UIMain')

local FlightController = require('flight_controller_class')
local FlightModeHover = require('flight_modes.hover')
local FlightModeOff = require('flight_modes.off')
local FlightModeTaxi = require('flight_modes.taxi')
local FlightModeAutoLand = require('flight_modes.auto_land')
local FlightModePlane = require('flight_modes.plane')

---------- SETUP ---------------------------
local config = require('setup')
local sensor_cluster = require('sensor_cluster')(config)

local modem = peripheral.wrap('left') --[[@as ccTweaked.peripheral.WiredModem]]
if modem == nil then
    error('Failed to wrap left peripheral (got none, expected wired modem)')
end

modem.open(constants.modem_broadcast_channel)
modem.open(config['unique_modem_channel'])
--------------------------------------------

---------- FLIGHT CONTROL SYSTEM -----------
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


local flight_controller = FlightController.new(subsystem_manager, sensor_cluster, flight_input_consumer)

local flight_mode_off = FlightModeOff.new(subsystem_manager, sensor_cluster)
local flight_mode_hover = FlightModeHover.new(subsystem_manager, sensor_cluster)
local flight_mode_plane = FlightModePlane.new(subsystem_manager, sensor_cluster)
local flight_mode_auto_land = FlightModeAutoLand.new(subsystem_manager, sensor_cluster)
local flight_mode_taxi = FlightModeTaxi.new(subsystem_manager, sensor_cluster)

flight_controller:setFlightMode(flight_mode_off)

---------------------------------------------

--------- UI Stuff --------------------------
local ui_main = UIMain.new(config['monitor_name'], input_manager)

local lbl_fm_off, lbl_fm_hover, lbl_fm_taxi, lbl_fm_plane, lbl_fm_auto_land

local function allLabelsRed()
    lbl_fm_off.background = colors.red
    lbl_fm_hover.background = colors.red
    lbl_fm_taxi.background = colors.red
    lbl_fm_plane.background = colors.red
    lbl_fm_auto_land.background = colors.red
end

lbl_fm_off = UITextElement.new(ui_main, 1, 1, 2, 1)
lbl_fm_off.text = 'Of'
lbl_fm_off.background = colors.green
lbl_fm_off.on_touch_callbacks:add(function()
    allLabelsRed()
    lbl_fm_off.background = colors.green
    flight_controller:setFlightMode(flight_mode_off)
    ui_main:draw()
end)

lbl_fm_taxi = UITextElement.new(ui_main, 3, 1, 2, 1)
lbl_fm_taxi.text = 'Ta'
lbl_fm_taxi.background = colors.red
lbl_fm_taxi.on_touch_callbacks:add(function()
    if true then
        warn('Taxi not implemented')
        return
    end
    allLabelsRed()
    lbl_fm_taxi.background = colors.green
    flight_controller:setFlightMode(flight_mode_taxi)
    ui_main:draw()
end)

lbl_fm_hover = UITextElement.new(ui_main, 5, 1, 2, 1)
lbl_fm_hover.text = 'Ho'
lbl_fm_hover.background = colors.red
lbl_fm_hover.on_touch_callbacks:add(function()
    allLabelsRed()
    lbl_fm_hover.background = colors.green
    flight_controller:setFlightMode(flight_mode_hover)
    ui_main:draw()
end)

lbl_fm_plane = UITextElement.new(ui_main, 7, 1, 2, 1)
lbl_fm_plane.text = 'Pl'
lbl_fm_plane.background = colors.red
lbl_fm_plane.on_touch_callbacks:add(function()
    if true then
        warn('Plane not implemented')
        return
    end
    allLabelsRed()
    lbl_fm_plane.background = colors.green
    flight_controller:setFlightMode(flight_mode_plane)
    ui_main:draw()
end)

lbl_fm_auto_land = UITextElement.new(ui_main, 9, 1, 2, 1)
lbl_fm_auto_land.text = 'AL'
lbl_fm_auto_land.background = colors.red
lbl_fm_auto_land.on_touch_callbacks:add(function()
    if true then
        warn('Auto land not implemented')
        return
    end
    allLabelsRed()
    lbl_fm_auto_land.background = colors.green
    flight_controller:setFlightMode(flight_mode_auto_land)
    ui_main:draw()
end)

ui_main:addElement(lbl_fm_off)
ui_main:addElement(lbl_fm_taxi)
ui_main:addElement(lbl_fm_hover)
ui_main:addElement(lbl_fm_plane)
ui_main:addElement(lbl_fm_auto_land)
ui_main:draw()

---------------------------------------------

local event_handlers = require('event_handlers')(subsystem_manager, input_manager, ui_main)

parallel.waitForAll(
    subsystem_manager:managementLoop(),
    require('../common/event_handler')(event_handlers),
    flight_controller:getControlLoop(),
    winch:getControlLoop()
)

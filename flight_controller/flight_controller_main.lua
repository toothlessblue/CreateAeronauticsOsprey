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
local UIMain = require('../common/UI/UIMain')
local UITextElement = require('../common/UI/UITextElement')
local UITextInputElement = require('../common/UI/UITextInputElement')
local UICompassElement = require('../common/UI/UICompassElement')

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

---- Flight mode labels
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
    allLabelsRed()
    lbl_fm_plane.background = colors.green
    flight_controller:setFlightMode(flight_mode_plane)
    flight_mode_plane:setTargetASL(sensor_cluster.altitude.getASL())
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

---- Altitude input
local input_asl_background, lbl_input_asl_prompt, lbl_input_asl_close, input_asl

input_asl_background = UITextElement.new(ui_main, 1, 1, 29, 5)
input_asl_background.background = colors.blue

lbl_input_asl_prompt = UITextElement.new(ui_main, 2, 2, 27, 1)
lbl_input_asl_prompt.text = 'Input new target ASL'
lbl_input_asl_prompt.background = colors.gray
lbl_input_asl_prompt.foreground = colors.white

lbl_input_asl_close = UITextElement.new(ui_main, 28, 2, 1, 1)
lbl_input_asl_close.background = colors.red

input_asl = UITextInputElement.new(ui_main, 2, 4, 27, 1)
input_asl.on_return_callbacks:add(function(text)
    lbl_input_asl_prompt.visible = false
    input_asl_background.visible = false
    input_asl.visible = false
    lbl_input_asl_close.visible = false
    ui_main:draw()

    local altitude = tonumber(text)
    if altitude == nil then
        return
    end

    flight_controller.flight_mode:setTargetASL(altitude)
end)

lbl_input_asl_close.on_touch_callbacks:add(function()
    lbl_input_asl_prompt.visible = false
    input_asl_background.visible = false
    input_asl.visible = false
    lbl_input_asl_close.visible = false
    ui_main:draw()
end)

lbl_input_asl_prompt.visible = false
input_asl_background.visible = false
input_asl.visible = false
lbl_input_asl_close.visible = false

---- Stat readouts
local lbl_altitude_asl = UITextElement.new(ui_main, 12, 1, 18, 1)
lbl_altitude_asl.background = colors.gray
lbl_altitude_asl.text = 'ASL: 0'

lbl_altitude_asl.on_touch_callbacks:add(function()
    lbl_input_asl_close.visible = true
    lbl_input_asl_prompt.visible = true
    input_asl.visible = true
    input_asl_background.visible = true
    input_asl.text = ''
    ui_main:draw()
end)

local lbl_altitude_agl = UITextElement.new(ui_main, 12, 2, 18, 1)
lbl_altitude_agl.background = colors.gray
lbl_altitude_agl.text = 'AGL: n/a'

local lbl_speed = UITextElement.new(ui_main, 12, 3, 18, 1)
lbl_speed.background = colors.gray
lbl_speed.text = 'Vel: 0m/s'

local lbl_fuel = UITextElement.new(ui_main, 12, 4, 18, 1)
lbl_fuel.background = colors.gray
lbl_fuel.text = 'Fuel: 0m'

local compass = UICompassElement.new(ui_main, 1, 5, 10, 1)

---- Final UI setup
ui_main:addElement(lbl_fm_off)
ui_main:addElement(lbl_fm_taxi)
ui_main:addElement(lbl_fm_hover)
ui_main:addElement(lbl_fm_plane)
ui_main:addElement(lbl_fm_auto_land)
ui_main:addElement(lbl_altitude_asl)
ui_main:addElement(lbl_altitude_agl)
ui_main:addElement(lbl_speed)
ui_main:addElement(lbl_fuel)
ui_main:addElement(compass)
ui_main:addElement(input_asl_background)
ui_main:addElement(input_asl)
ui_main:addElement(lbl_input_asl_prompt)
ui_main:addElement(lbl_input_asl_close)

local function uiUpdateLoop()
    while true do
        local asl = sensor_cluster.altitude.getASL()
        local target_asl = flight_controller.flight_mode:getTargetASL()
        local agl = sensor_cluster.altitude.getAGL()
        local speed = sensor_cluster.velocity.getSpeed()
        local fuel_time = sensor_cluster.fuel.getTimeString()
        local fuel_percent = string.format('%.3f%%', sensor_cluster.fuel.getPercent() * 100)

        if agl == nil then
            lbl_altitude_agl.text = string.format('AGL: >62m', agl)
        else
            lbl_altitude_agl.text = string.format('AGL: %dm', agl)
        end

        if target_asl == nil then
            lbl_altitude_asl.text = string.format('ASL: %dm', asl)
        else
            lbl_altitude_asl.text = string.format('ASL: %d/%d', asl, target_asl)
        end

        lbl_speed.text = string.format('Vel: %.1fm/s', speed)

        -- Switch between fuel time / percent every 5 seconds
        if math.fmod(math.floor(os.clock() / 5), 2) == 0 then
            lbl_fuel.text = string.format('Fue: %s', fuel_time)
        else
            lbl_fuel.text = string.format('Fue: %s', fuel_percent)
        end

        compass:setBearing(sensor_cluster.navigation.getHeading())

        ui_main:draw()

        sleep(0.2)
    end
end

---------------------------------------------

local event_handlers = require('event_handlers')(subsystem_manager, input_manager, ui_main)

parallel.waitForAll(
    subsystem_manager:managementLoop(),
    require('../common/event_handler')(event_handlers),
    flight_controller:getControlLoop(),
    winch:getControlLoop(),
    uiUpdateLoop
)

local FlightMode = require('flight_modes.flight_mode')
local PIDController = require('../common/pid_controller')

---@class FlightModeHover: FlightMode
---@field roll_pid PIDController
---@field pitch_pid PIDController
---@field bearing_speed_pid PIDController
---@field velocity_x_pid PIDController
---@field velocity_z_pid PIDController
---@field altitude_pid PIDController
---@field sensor_cluster table
---@field rotor_left RotorSubsystem
---@field rotor_right RotorSubsystem
---@field tail_rotor TailRotorSubsystem
local FlightModeHover = {}
FlightModeHover.__index = FlightModeHover
setmetatable(FlightModeHover, FlightMode)

function FlightModeHover.new(subsystem_manager, sensor_cluster)
    local parent = FlightMode.new(subsystem_manager, sensor_cluster)
    local self = setmetatable(parent, FlightModeHover)

    self.roll_pid = PIDController.new(0.03, 0.001, 0.05)
    self.roll_pid.error_steps = 3
    self.roll_pid.input_rounding = 1000
    self.pitch_pid = PIDController.new(0.4, 0.008, 3.0)
    self.bearing_speed_pid = PIDController.new(0.5, 0.1, 0.3)

    self.velocity_x_pid = PIDController.new(0.2, 0.001, 0.05)
    self.velocity_z_pid = PIDController.new(0.07, 0.001, 0.01)
    self.velocity_z_pid.error_steps = 10

    self.altitude_pid = PIDController.new(2.0, 0.07, 5.0)
    self.altitude_pid.maximum_fi = 200
    self.altitude_pid.minimum_fi = 0
    self.altitude_pid:setPoint(self.sensor_cluster.altitude.getASL())

    self.rotor_left = subsystem_manager:get('rotor-left')
    self.rotor_right = subsystem_manager:get('rotor-right')
    self.tail_rotor = subsystem_manager:get('tail-rotor')

    return self
end

---@param input_consumer InputConsumer
function FlightModeHover:inputTick(input_consumer)
    if input_consumer:isKeyPressed(keys.t) then
        self.altitude_pid:setPoint(self.altitude_pid.set_point + 1)
    elseif input_consumer:isKeyPressed(keys.g) then
        self.altitude_pid:setPoint(self.altitude_pid.set_point - 1)
    end

    if input_consumer:isKeyPressed(keys.w) then
        self.velocity_x_pid:setPoint(-30.0)
    elseif input_consumer:isKeyPressed(keys.s) then
        self.velocity_x_pid:setPoint(30.0)
    else
        self.velocity_x_pid:setPoint(0.0)
    end

    if input_consumer:isKeyPressed(keys.e) then
        self.bearing_speed_pid:setPoint(-0.15)
    elseif input_consumer:isKeyPressed(keys.q) then
        self.bearing_speed_pid:setPoint(0.15)
    else
        self.bearing_speed_pid:setPoint(0.0)
    end

    if input_consumer:isKeyPressed(keys.d) then
        self.velocity_z_pid:setPoint(-15)
    elseif input_consumer:isKeyPressed(keys.a) then
        self.velocity_z_pid:setPoint(15)
    else
        self.velocity_z_pid:setPoint(0.0)
    end
end

function FlightModeHover:hoverTick()
    local current_speed = table.pack(self.sensor_cluster.velocity.getRotated())
    local pitch = self.sensor_cluster.gimbal.getPitch()
    local roll = self.sensor_cluster.gimbal.getRoll()
    local angular_speed = self.sensor_cluster.gimbal.getRates()
    local current_altitude = self.sensor_cluster.altitude.getASL()

    self.altitude_pid:tick(current_altitude)
    self.pitch_pid:tick(pitch)
    self.bearing_speed_pid:tick(angular_speed[2])
    self.velocity_x_pid:tick(current_speed[1])
    self.velocity_z_pid:tick(current_speed[3])
    local velocity_z_control = math.clamp(-0.2, 0.2, self.velocity_z_pid:getOutput() * 0.3)
    self.roll_pid:setPoint(velocity_z_control)
    self.roll_pid:tick(roll)

    local yaw_speed_control = math.clamp(-1.0, 1.0, self.bearing_speed_pid:getOutput() * 0.8)
    local velocity_x_control = math.clamp(-0.3, 0.3, self.velocity_x_pid:getOutput() * 0.3)

    local rotor_target_angle = pitch

    local roll_control = (self.roll_pid:getOutput() * 0.5)
    local pitch_control = (self.pitch_pid:getOutput() * 0.8)
    local altitude_control = math.clamp(0, 0.9, self.altitude_pid:getOutput() / 200)

    self.rotor_left:setTargetAngle(rotor_target_angle - yaw_speed_control - velocity_x_control)
    self.rotor_right:setTargetAngle(rotor_target_angle + yaw_speed_control - velocity_x_control)

    self.rotor_left:setPropellerSpeed(altitude_control + -roll_control)
    self.rotor_right:setPropellerSpeed(altitude_control + roll_control)
    self.tail_rotor:setPropellerSpeed(-pitch_control)
end

function FlightModeHover:tick(input_consumer)
    FlightMode.tick(self, input_consumer)

    self:inputTick(input_consumer)
    self:hoverTick()
end

function FlightModeHover:getTargetASL()
    return self.altitude_pid.set_point
end

function FlightModeHover:setTargetASL(asl)
    self.altitude_pid:setPoint(asl)
end

function FlightModeHover:onActivate() end

function FlightModeHover:onDeactivate() end

return FlightModeHover

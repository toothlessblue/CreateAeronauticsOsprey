local FlightMode = require('flight_modes.flight_mode')
local PIDController = require('../common/pid_controller')
local FORWARD_ANGLE = (math.pi/2) * (3/4)
local lerp = require('../common/lerp')

---@class FlightModePlane: FlightMode
---@field rotor_left RotorSubsystem
---@field rotor_right RotorSubsystem
---@field tail_rotor TailRotorSubsystem
---@field pitch_pid PIDController
---@field altitude_pid PIDController
---@field roll_pid PIDController
---@field init_angle_left number
---@field init_angle_right number
---@field init_speed_left number
---@field init_speed_right number
---@field init_time number
local FlightModePlane = {}
FlightModePlane.__index = FlightModePlane
setmetatable(FlightModePlane, FlightMode)

function FlightModePlane.new(subsystem_manager, sensor_cluster)
    local parent = FlightMode.new(subsystem_manager, sensor_cluster)
    local self = setmetatable(parent, FlightModePlane)

    self.pitch_pid = PIDController.new(0.5, 0.1, 1.0)
    self.altitude_pid = PIDController.new(0.3, 0.1, 0.7)
    self.roll_pid = PIDController.new(0.3, 0.01, 0.5)

    self.rotor_left = subsystem_manager:get('rotor-left')
    self.rotor_right = subsystem_manager:get('rotor-right')
    self.tail_rotor = subsystem_manager:get('tail-rotor')

    self.init_angle_left = 0
    self.init_angle_right = 0
    self.init_speed_left = 0
    self.init_speed_right = 0


    return self
end

function FlightModePlane:onActivate()
    self.init_time = os.clock() * 1000
    self.init_angle_left = self.rotor_left.last_target_angle
    self.init_angle_right = self.rotor_right.last_target_angle
    self.init_speed_left = self.rotor_left.last_propeller_speed
    self.init_speed_right = self.rotor_right.last_propeller_speed
end

function FlightModePlane:onDeactivate() end

function FlightModePlane:tick(input_consumer)
    FlightMode.tick(self, input_consumer)

    local turn_input = 0

    if input_consumer:isKeyPressed(keys.q) then
        turn_input = -1
    elseif input_consumer:isKeyPressed(keys.e) then
        turn_input = 1
    end

    local turn_value_l = math.max(0, -0.2 * turn_input)
    local turn_value_r = math.max(0, 0.2 * turn_input)

    local smooth_lerp_v = math.clamp(0, 1, ((os.clock() * 1000) - self.init_time) / 5000)

    local roll = self.sensor_cluster.gimbal.getRoll()
    self.roll_pid:tick(roll)
    local roll_control = self.roll_pid:getOutput() * 0.3 * (1 + (0.1 * math.abs(turn_input)))

    local altitude = self.sensor_cluster.altitude.getASL()
    self.altitude_pid:tick(altitude)
    local altitude_control = math.clamp(0, 1.0, self.altitude_pid:getOutput() * 0.3)

    local pitch = self.sensor_cluster.gimbal.getPitch()
    self.pitch_pid:tick(pitch)
    local pitch_control = (self.pitch_pid:getOutput() * 0.8)
    self.tail_rotor:setPropellerSpeed(-pitch_control)

    self.rotor_left:setTargetAngle(lerp(self.init_angle_left, FORWARD_ANGLE + roll_control - altitude_control, smooth_lerp_v))
    self.rotor_right:setTargetAngle(lerp(self.init_angle_right, FORWARD_ANGLE - roll_control - altitude_control, smooth_lerp_v))

    self.rotor_left:setPropellerSpeed(lerp(self.init_speed_left, 1.0 - turn_value_l, smooth_lerp_v))
    self.rotor_right:setPropellerSpeed(lerp(self.init_speed_right, 1.0 - turn_value_r, smooth_lerp_v))

end

function FlightModePlane:setTargetASL(asl)
    self.altitude_pid:setPoint(asl)
end

function FlightModePlane:getTargetASL()
    return self.altitude_pid.set_point
end

return FlightModePlane

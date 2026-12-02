local PIDController = require('../common/pid_controller')

---@param subsystems SubsystemManager
---@param pid_graph PIDGraph 
---@param sensor_cluster table
---@param input_manager InputManager
return function(subsystems, pid_graph, sensor_cluster, input_manager)
    local roll_pid = PIDController.new(0.15, 0.005, 0.4)
    roll_pid.error_steps = 2
    roll_pid.input_rounding = 1000
    local pitch_pid = PIDController.new(0.4, 0.008, 3.0)
    local bearing_speed_pid = PIDController.new(0.5, 0.1, 0.3)

    local velocity_x_pid = PIDController.new(0.2, 0.001, 0.05)
    local velocity_z_pid = PIDController.new(0.1, 0.001, 0.01)
    velocity_z_pid.error_steps = 10

    local altitude_pid = PIDController.new(2.0, 0.07, 5.0)
    altitude_pid:setPoint(sensor_cluster.altitude.getHeight())

    local rotorLeft = subsystems:get('rotor-left')
    local rotorRight = subsystems:get('rotor-right')
    local tailRotor = subsystems:get('tail-rotor')

    local graph_data = pid_graph.data

    local function putPidIntoGraph(p, i, d, pid)
        table.insert(graph_data[1].data, p)
        table.insert(graph_data[2].data, i)
        table.insert(graph_data[3].data, d)
        table.insert(graph_data[4].data, pid.set_point)
        table.insert(graph_data[5].data, pid.current_value)
        table.insert(graph_data[6].data, pid.set_point - pid.current_value)
        table.insert(graph_data[7].data, pid:getOutput())
    end

    return function()
        while true do
            if subsystems:getCriticalityStatus() > 1 then
                break
            end
            sleep(0.1)
        end

        print('All systems readied')

        rotorLeft:setPropellerSpeed(0)
        rotorRight:setPropellerSpeed(0)
        tailRotor:setPropellerSpeed(0)

        while true do
            sleep(0.2)

            if input_manager:isKeyPressed(keys.t) then
                altitude_pid:setPoint(altitude_pid.set_point + 1)
            elseif input_manager:isKeyPressed(keys.g) then
                altitude_pid:setPoint(altitude_pid.set_point - 1)
            end

            local current_speed = table.pack(sensor_cluster.velocity.getRotated())
            local pitch = sensor_cluster.gimbal.getPitch()
            local roll = sensor_cluster.gimbal.getRoll()
            local angular_speed = sensor_cluster.gimbal.getRates()
            local current_altitude = sensor_cluster.altitude.getHeight()

            altitude_pid:tick(current_altitude)
            pitch_pid:tick(pitch)
            bearing_speed_pid:tick(angular_speed[2])
            velocity_x_pid:tick(current_speed[1])
            velocity_z_pid:tick(current_speed[3])
            local velocity_z_control = math.clamp(-0.2, 0.2, velocity_z_pid:getOutput() * 0.3)

            local p, i, d = roll_pid:tick(roll - velocity_z_control)

            putPidIntoGraph(p, i, d, roll_pid)

            local yaw_speed_control = math.clamp(-1.0, 1.0, bearing_speed_pid:getOutput() * 0.8)
            local velocity_x_control = math.clamp(-0.3, 0.3, velocity_x_pid:getOutput() * 0.3)

            local rotor_target_angle = pitch

            rotorLeft:setTargetAngle(rotor_target_angle - yaw_speed_control - velocity_x_control)
            rotorRight:setTargetAngle(rotor_target_angle + yaw_speed_control - velocity_x_control)

            local roll_control = (roll_pid:getOutput() * 0.2)
            local pitch_control = (pitch_pid:getOutput() * 0.8)
            local altitude_control = math.clamp(0, 0.8, altitude_pid:getOutput() / 200)

            rotorLeft:setPropellerSpeed(altitude_control + -roll_control)
            rotorRight:setPropellerSpeed(altitude_control + roll_control)
            tailRotor:setPropellerSpeed(-pitch_control)
        end
    end
end

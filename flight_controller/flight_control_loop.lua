local PIDController = require('../common/pid_controller')

return function(config, rotorLeft, rotorRight, tailRotor, pid_graph, altitude_pid_controller, sensor_cluster)
    local roll_pid_controller = PIDController.new(0.05, 0.0, 0.38)
    roll_pid_controller.error_steps = 2
    local pitch_pid_controller = PIDController.new(0.4, 0.008, 3.0)
    local bearing_speed_pid_controller = PIDController.new(0.5, 0.1, 0.3)
    local velocity_x_pid = PIDController.new(0.2, 0.001, 0.05)

    pitch_pid_controller:setPoint(-math.pi / 5)

    local velocity_z_pid = PIDController.new(0.15, 0.001, 0.05)
    velocity_z_pid.error_steps = 10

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
            if rotorLeft.ready and rotorRight.ready and tailRotor.ready then
                break
            end
            sleep(0.05)
        end

        print('All systems readied')

        rotorLeft:setPropellerSpeed(0)
        rotorRight:setPropellerSpeed(0)
        tailRotor:setPropellerSpeed(0)

        while true do
            sleep(0.2)

            local current_speed = table.pack(sensor_cluster.velocity.getRotated())
            local current_angles = sensor_cluster.gimbal.getAngles()
            local angular_speed = sensor_cluster.gimbal.getRates()
            local current_altitude = sensor_cluster.altitude.getHeight()

            altitude_pid_controller:tick(current_altitude)
            pitch_pid_controller:tick(current_angles[2])
            bearing_speed_pid_controller:tick(angular_speed[2])
            velocity_x_pid:tick(current_speed[1])
            velocity_z_pid:tick(current_speed[3])
            local velocity_z_control = math.clamp(-0.2, 0.2, velocity_z_pid:getOutput() * 0.3)

            local p, i, d = roll_pid_controller:tick(current_angles[1] - velocity_z_control)

            putPidIntoGraph(p, i, d, roll_pid_controller)

            local yaw_speed_control = math.clamp(-1.0, 1.0, bearing_speed_pid_controller:getOutput() * 0.8)
            local velocity_x_control = math.clamp(-0.3, 0.3, velocity_x_pid:getOutput() * 0.3)

            local rotor_target_angle = current_angles[2]

            rotorLeft:setTargetAngle(rotor_target_angle - yaw_speed_control - velocity_x_control)
            rotorRight:setTargetAngle(rotor_target_angle + yaw_speed_control - velocity_x_control)

            local roll_control = (roll_pid_controller:getOutput() * 0.2)
            local pitch_control = (pitch_pid_controller:getOutput() * 0.8)
            local altitude_control = math.clamp(0, 0.8, altitude_pid_controller:getOutput() / 200)

            rotorLeft:setPropellerSpeed(altitude_control + -roll_control)
            rotorRight:setPropellerSpeed(altitude_control + roll_control)
            tailRotor:setPropellerSpeed(-pitch_control)
        end
    end
end

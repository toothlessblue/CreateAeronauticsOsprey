local PIDController = require('../common/pid_controller')

return function(config, rotorLeft, rotorRight, tailRotor, pid_graph, altitude_pid_controller)
    local gimbal = peripheral.wrap(config['gimbal_sensor_name'])
    local altimeter = peripheral.wrap(config['altitude_sensor_name'])

    local roll_pid_controller = PIDController.new(0.2, 0.005, 1.5)
    local pitch_pid_controller = PIDController.new(0.25, 0.005, 3.0)

    local graph_data = pid_graph.data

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

            local current_angles = gimbal.getAnglesRad()
            local current_altitude = altimeter.getHeight()

            local p, i, d = altitude_pid_controller:tick(current_altitude)
            roll_pid_controller:tick(current_angles[1])
            pitch_pid_controller:tick(current_angles[2])
            table.insert(graph_data[1].data, p)
            table.insert(graph_data[2].data, i)
            table.insert(graph_data[3].data, d)
            table.insert(graph_data[4].data, pitch_pid_controller.set_point)
            table.insert(graph_data[5].data, current_altitude)
            table.insert(graph_data[6].data, altitude_pid_controller.set_point - current_altitude)
            table.insert(graph_data[7].data, altitude_pid_controller:getOutput())

            local rotor_target_angle = current_angles[2]

            rotorLeft:setTargetAngle(rotor_target_angle)
            rotorRight:setTargetAngle(rotor_target_angle)

            local roll_control = (roll_pid_controller:getOutput() * 0.2)
            local pitch_control = (pitch_pid_controller:getOutput() * 0.8)
            local altitude_control = math.max(0, math.min(altitude_pid_controller:getOutput() / 200, 0.8))

            rotorLeft:setPropellerSpeed(altitude_control + -roll_control)
            rotorRight:setPropellerSpeed(altitude_control + roll_control)
            tailRotor:setPropellerSpeed(-pitch_control)
        end
    end
end

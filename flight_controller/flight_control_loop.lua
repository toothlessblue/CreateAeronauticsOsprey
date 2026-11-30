local PIDController = require('../common/pid_controller')
local GraphDrawer = require('../common/graph_drawer')

return function(config, rotorLeft, rotorRight, tailRotor, pid_graph)
    local gimbal = peripheral.wrap(config['gimbal_sensor_name'])

    local roll_pid_controller = PIDController.new(0.3, 0.005, 0.3)
    local pitch_pid_controller = PIDController.new(0.25, 0.005, 0.3)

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
            sleep(0.05)

            local current_angles = gimbal.getAnglesRad()

            roll_pid_controller:tick(current_angles[1])
            local p, i, d = pitch_pid_controller:tick(current_angles[2])
            table.insert(graph_data[1].data, p)
            table.insert(graph_data[2].data, i)
            table.insert(graph_data[3].data, d)
            table.insert(graph_data[4].data, pitch_pid_controller.set_point)
            table.insert(graph_data[5].data, current_angles[2])
            table.insert(graph_data[6].data, pitch_pid_controller.set_point - current_angles[2])
            table.insert(graph_data[7].data, pitch_pid_controller:getOutput())

            local rotor_target_angle = current_angles[2]

            rotorLeft:setTargetAngle(rotor_target_angle)
            rotorRight:setTargetAngle(rotor_target_angle)

            local roll_control = (roll_pid_controller:getOutput() * 0.2)
            local pitch_control = (pitch_pid_controller:getOutput() * 0.8)

            rotorLeft:setPropellerSpeed(0.8 + -roll_control)
            rotorRight:setPropellerSpeed(0.8 + roll_control)
            tailRotor:setPropellerSpeed(-pitch_control)
        end
    end
end

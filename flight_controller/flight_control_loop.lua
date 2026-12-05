local FlightModeHover = require('flight_modes.hover')

---@param subsystem_manager SubsystemManager
---@param sensor_cluster table
---@param input_manager InputManager
return function(subsystem_manager, sensor_cluster, input_manager)
    local hover_loop = FlightModeHover.new(subsystem_manager, input_manager, sensor_cluster)

    return function()
        while true do
            if subsystem_manager:getCriticalityStatus() > 1 then
                break
            end
            sleep(0.1)
        end

        print('System criticality > 1')

        while true do
            sleep(0.2)

            hover_loop:tick()
        end
    end
end

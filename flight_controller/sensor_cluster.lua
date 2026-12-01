local rotateVelocity = require('../common/rotate_velocity')

local function wrapPeripheralOrError(peripheral_id)
    local p = peripheral.wrap(peripheral_id)

    if p == nil then
        error(string.format('Failed to get peripheral with id "%s"', peripheral_id))
    end

    return p
end

return function(config)
    local gimbal_sensor = wrapPeripheralOrError(config['gimbal_sensor_name'])
    local velocity_sensor_x = wrapPeripheralOrError(config['velocity_sensor_x_name'])
    local velocity_sensor_y = wrapPeripheralOrError(config['velocity_sensor_y_name'])
    local velocity_sensor_z = wrapPeripheralOrError(config['velocity_sensor_z_name'])
    local altitude_sensor = wrapPeripheralOrError(config['altitude_sensor_name'])

    local obj -- split definition and assignment so functions can use each other
    obj = {
        gimbal = {
            getAngles = function()
                return gimbal_sensor.getAnglesRad()
            end,
            getRates = function()
                return gimbal_sensor.getAngularRatesRad()
            end,
        },
        velocity = {
            getRaw = function()
                return velocity_sensor_x.getVelocity(), velocity_sensor_y.getVelocity(), velocity_sensor_z.getVelocity()
            end,
            getRotated = function()
                local gimbal_x, gimbal_z = table.unpack(gimbal_sensor.getAnglesRad())
                local velocity_x, velocity_y, velocity_z = obj.velocity.getRaw()
                return rotateVelocity(velocity_x, velocity_y, velocity_z, gimbal_x, gimbal_z)
            end,
        },
        altitude = {
            getHeight = function()
                return altitude_sensor.getHeight()
            end,
        },
    }

    return obj
end

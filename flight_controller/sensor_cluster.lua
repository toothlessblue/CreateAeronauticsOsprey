local rotateVelocity = require('../common/rotate_velocity')
local qpi = math.pi / 4

local function wrapPeripheralOrError(peripheral_id)
    local p = peripheral.wrap(peripheral_id)

    if p == nil then
        error(string.format('Failed to get peripheral with id "%s"', peripheral_id))
    end

    return p
end

local function normalise(vector)
    local magnitude = math.sqrt(vector[1] ^ 2 + vector[2] ^ 2 + vector[3] ^ 2)
    return {
        vector[1] / magnitude,
        vector[2] / magnitude,
        vector[3] / magnitude,
    }
end

local function signedAngleToUp(v)
    local angle = math.atan(v[2], v[1]) - (math.pi / 2)

    if angle > math.pi then
        angle = angle - 2 * math.pi
    elseif angle <= -math.pi then
        angle = angle + 2 * math.pi
    end

    return angle
end

return function(config)
    local gimbal_sensor = wrapPeripheralOrError(config['gimbal_sensor_name'])
    local velocity_sensor_x = wrapPeripheralOrError(config['velocity_sensor_x_name'])
    local velocity_sensor_y = wrapPeripheralOrError(config['velocity_sensor_y_name'])
    local velocity_sensor_z = wrapPeripheralOrError(config['velocity_sensor_z_name'])
    local altitude_sensor = wrapPeripheralOrError(config['altitude_sensor_name'])
    local optical_sensor_y = wrapPeripheralOrError(config['down_optical_sensor_name'])

    local obj -- split definition and assignment so functions can use each other
    obj = {
        gimbal = {
            getGravity = function()
                return normalise(gimbal_sensor.getGravity())
            end,
            getPitch = function()
                local gravity = obj.gimbal.getGravity()

                return signedAngleToUp({ -gravity[1], -gravity[2] })
            end,
            getRoll = function()
                local gravity = obj.gimbal.getGravity()

                return signedAngleToUp({ -gravity[3], -gravity[2] })
            end,
            getRates = function()
                return gimbal_sensor.getAngularRatesRad()
            end,
        },
        velocity = {
            ---@return number
            ---Returns the magnitude of the raw velocity vector
            getSpeed = function()
                local x,y,z = obj.velocity.getRaw()
                return math.sqrt((x ^ 2) + (y ^ 2) + (z ^ 2))
            end,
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
            getASL = function()
                return altitude_sensor.getHeight()
            end,
            getAGL = function()
                if not optical_sensor_y.hasHit() then
                    return nil
                end

                -- the sensor is 2 blocks off the ground when landed
                return optical_sensor_y.getDistance() - 2
            end
        },
    }

    return obj
end

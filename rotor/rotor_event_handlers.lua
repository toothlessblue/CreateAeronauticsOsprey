return function(config, rotor, modem)
    local payload_handlers = {
        marco = function(payload, replyChannel)
            print('Marco, polo!')
            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'polo' })
        end,

        identify = function(payload, replyChannel)
            modem.transmit(replyChannel, config.unique_modem_channel, {
                id = string.format('rotor-%s', config.rotor_side),
                nonce = payload.nonce
            })
        end,

        getRotorData = function(payload, replyChannel)
            local data = {
                current = rotor.current,
                distance = rotor.distance,
                speed_value = rotor.speed_value,
                gearshift_value = rotor.gearshift_value,
                at1 = rotor.at1,
                at2 = rotor.at2,
                target_angle = rotor.target_angle,
                pt1 = rotor.pt1,
                pt2 = rotor.pt2,
                propeller_speed = rotor.propeller_speed,
            }

            modem.transmit(replyChannel, config.unique_modem_channel, {
                call = 'getRotorData',
                nonce = payload.nonce,
                data = data,
            })
        end,

        setTargetAngle = function(payload, replyChannel)
            rotor.target_angle = payload.target

            modem.transmit(replyChannel, config.unique_modem_channel, {
                call = 'setTargetAngle',
                nonce = payload.nonce,
            })
        end,

        setPropellerSpeed = function(payload, replyChannel)
            rotor.propeller_speed = payload.speed

            modem.transmit(replyChannel, config.unique_modem_channel, {
                call = 'setPropellerSpeed',
                nonce = payload.nonce
            })
        end,
    }

    return {
        modem_message = function(event_data)
            local event, side, channel, replyChannel, payload, distance = table.unpack(event_data)

            if type(payload) ~= 'table' then
                return
            end
            if payload.call == nil then
                return
            end

            local handler = payload_handlers[payload.call]
            if handler == nil then
                return
            end

            handler(payload, replyChannel)
        end,

        monitor_touch = function(event_data) end,
    }
end

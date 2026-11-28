return function(config, rotor, modem)
    local payload_handlers = {
        marco = function(_, replyChannel)
            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'polo' })
        end,

        identify = function(payload, replyChannel)
            modem.transmit(replyChannel, config.unique_modem_channel, {
                id = 'tail-rotor',
                nonce = payload.nonce
            })
        end,

        setSpeed = function(payload, replyChannel)
            rotor.setSpeed(payload.speed)

            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'setSpeed', nonce = payload.nonce })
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
    }
end

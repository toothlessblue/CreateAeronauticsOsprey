return function(config, rotor, modem)
    local payload_handlers = {
        marco = function(_, replyChannel)
            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'polo' })
        end,

        identify = function(payload, replyChannel)
            print('got identify packet!', replyChannel, config.unique_modem_channel)
            modem.transmit(replyChannel, config.unique_modem_channel, {
                call = 'identify',
                id = 'tail-rotor',
                computer_id = modem.getNameLocal(),
                nonce = payload.nonce,
            })
        end,

        setPropellerSpeed = function(payload, replyChannel)
            rotor.setSpeed(payload.speed)

            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'setSpeed', nonce = payload.nonce })
        end,
    }

    return {
        modem_message = {
            require('../common/modem_message_event_handler')(payload_handlers),
        },
    }
end

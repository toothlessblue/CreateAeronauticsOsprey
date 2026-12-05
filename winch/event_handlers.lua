return function(config, modem, winch)
    local payload_handlers = {
        marco = function(_, replyChannel)
            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'polo' })
        end,

        identify = function(payload, replyChannel)
            modem.transmit(replyChannel, config.unique_modem_channel, {
                call = 'identify',
                id = 'winch',
                computer_id = modem.getNameLocal(),
                nonce = payload.nonce,
            })
        end,

        setTargetLength = function(payload, replyChannel)
            winch:setTargetLength(payload['length'])
            modem.transmit(replyChannel, config.unique_modem_channel, { call = 'setWinchLength', nonce = payload.nonce })
        end,
    }

    return {
        modem_message = {
            require('../common/modem_message_event_handler')(payload_handlers),
        },
    }
end

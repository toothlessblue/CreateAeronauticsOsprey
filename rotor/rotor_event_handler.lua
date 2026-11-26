return function(config, rotor, modem)
    local event_handlers = {
        modem_message = function(event_data) 
            local event, side, channel, replyChannel, payload, distance = table.unpack(event_data) 

            if type(message) ~= 'table' then return end
            if payload.call == nil then return end

            if payload.call == 'marco' then
                modem.transmit(replyChannel, 1, {call = 'polo'})
            end
        end,

        monitor_touch = function(event_data)

        end
    }

    return {
        loop = function()
            while true do
                local event_data = { os.pullEvent() }
                if event_handlers[event_data[1]] ~= nil then
                    event_handlers[event_data[1]](event_data)
                end
            end
        end,
    }
end

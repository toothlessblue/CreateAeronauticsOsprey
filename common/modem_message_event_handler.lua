return function(payload_handlers)
    return function(event_data)
        local _, _, _, replyChannel, payload, _ = table.unpack(event_data)

        if type(payload) ~= 'table' then
            return
        end

        if payload.call == nil then
            return
        end

        local handlers = payload_handlers[payload.call]
        if handlers == nil then
            return
        end

        if type(handlers) == 'table' then
            for k,handler in pairs(handlers) do
                if k ~= 'n' then
                    handler(payload, replyChannel)
                end
            end

        elseif type(handlers) == 'function' then
            handlers(payload, replyChannel)
        end
    end
end

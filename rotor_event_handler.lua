return function(config, rotor)
    local event_handlers = {
        modem = function(event_data) 
            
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

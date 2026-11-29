return function(handlers)
    return function()
        print('Beginning event handler loop')

        while true do
            local event_data = table.pack(os.pullEvent())

            if type(handlers[event_data[1]]) == 'function' then
                handlers[event_data[1]](event_data)

            elseif type(handlers[event_data[1]]) == 'table' then
                for k, v in pairs(handlers[event_data[1]]) do
                    if k ~= 'n' then
                        v(event_data)
                    end
                end
            end
        end
    end
end

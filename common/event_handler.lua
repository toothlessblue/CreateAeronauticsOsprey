return function(handlers)
    return function()
        while true do
            local event_data = table.pack(os.pullEvent())

            if handlers[event_data[1]] then
                handlers[event_data[1]](event_data)
            end
        end
    end
end

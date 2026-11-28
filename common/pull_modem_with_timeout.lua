return function(timeout)
    local event_data = nil
    parallel.waitForAny(function()
        event_data = table.pack(os.pullEvent('modem_message'))
    end, function()
        os.sleep(timeout)
    end)

    return event_data
end

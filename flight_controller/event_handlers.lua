local table_join = require('../common/table_join')
local modem_message_event_handler = require('../common/modem_message_event_handler')


return function(subsystem_manager)
    return {
        modem_message = modem_message_event_handler({
            identify = subsystem_manager:getIdentifyReplyHandlers(),
        }),

        timer = subsystem_manager:getTimerHandlers(),

        subsystem_unready = function(event_data)
            local _, subsystem = table.unpack(event_data)

            print('Subsystem unreadied ', subsystem.id)
        end,

        subsystem_ready = function(event_data)
            local _, subsystem = table.unpack(event_data)

            print('Subsystem readied ', subsystem.id)
        end,
    }
end

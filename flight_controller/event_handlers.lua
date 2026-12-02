local modem_message_event_handler = require('../common/modem_message_event_handler')

---@param subsystem_manager SubsystemManager
---@param input_manager InputManager
return function(subsystem_manager, input_manager)
    return {
        modem_message = {modem_message_event_handler({
            identify = subsystem_manager:getIdentifyReplyHandlers(),
        })},

        timer = subsystem_manager:getTimerHandlers(),

        subsystem_unready = function(event_data)
            local _, subsystem = table.unpack(event_data)

            print('Subsystem unreadied ', subsystem.id)
        end,

        subsystem_ready = function(event_data)
            local _, subsystem = table.unpack(event_data)

            print('Subsystem readied ', subsystem.id)
        end,

        key = input_manager:getKeyEventHandler(),
        key_up = input_manager:getKeyUpEventHandler()
    }
end

local modem_message_event_handler = require('../common/modem_message_event_handler')

---@param subsystem_manager SubsystemManager
---@param input_manager InputManager
---@param ui_main UIMain
return function(subsystem_manager, input_manager, ui_main)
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

        monitor_touch = ui_main:getTouchEventHandler(),
        key = input_manager:getKeyEventHandler(),
        key_up = input_manager:getKeyUpEventHandler()
    }
end

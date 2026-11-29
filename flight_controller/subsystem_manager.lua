local constants = require('constants')
local criticality = require('../common/criticality_enum')
local subsystem_class = require('subsystem')
local table_map = require('../common/table_map')

return function(config, modem)
    return {
        subsystems = {},

        addSubsystem = function(self, id, criticality_level)
            self.subsystems[id] = subsystem_class.new(config, modem, id, criticality_level)

            print('Added subsystem', id)
        end,

        broadcastIdentifyPing = function()
            modem.transmit(constants.modem_broadcast_channel, config.unique_modem_channel, {
                call = 'identify',
            })
        end,

        getIdentifyReplyHandlers = function(self)
            return table_map(self.subsystems, function(_, v)
                return v:getIdentifyHandler()
            end)
        end,

        getTimerHandlers = function(self)
            return table_map(self.subsystems, function(_, v)
                return v:getTimerHandler()
            end)
        end,

        getReadinessReport = function(self)
            local missing = {}
            local status = criticality.NON_CRITICAL

            for k, system in pairs(self.subsystems) do
                if k ~= 'n' then
                    if not system.ready then
                        table.insert(missing, self.subsystems[system.id])

                        if status > system.criticality then
                            status = system.criticality
                        end
                    end
                end
            end

            return {
                missing_systems = missing,
                criticality = 3,
            }
        end,

        loop = function(self)
            return function()
                print('Beginning subsystem management loop')

                while true do
                    sleep(5)

                    self:broadcastIdentifyPing()
                end
            end
        end,
    }
end

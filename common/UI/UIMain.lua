---@class UIMain
---@field monitor_id string
---@field monitor ccTweaked.peripheral.Monitor
local UIMain = {}
UIMain.__index = UIMain

---@param monitor_id string
function UIMain.new(monitor_id)
    local self = setmetatable({}, UIMain)

    self.monitor_id = monitor_id
    self.monitor = peripheral.wrap(monitor_id) --[[@as ccTweaked.peripheral.Monitor]]

    return self
end

---@param x number
---@param y number
function UIMain:onTouch(x, y)

end

function UIMain:getTouchEventHandler()
    local me = self

    return function(event_data)
        local _, monitor_id, x, y = table.unpack(event_data)

        if monitor_id ~= self.monitor_id then
            return
        end

        me:onTouch(x, y)
    end
end

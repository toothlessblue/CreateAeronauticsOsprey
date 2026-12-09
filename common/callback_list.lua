---@class CallbackList
---@field callbacks function[]
local CallbackList = {}
CallbackList.__index = CallbackList

function CallbackList.new()
    local self = setmetatable({}, CallbackList)
    self.callbacks = {}
    return self
end

function CallbackList:emit(...)
    for i = 1, #self.callbacks do
        self.callbacks[i](...)
    end
end

function CallbackList:add(callback)
    table.insert(self.callbacks, callback)
end

return CallbackList

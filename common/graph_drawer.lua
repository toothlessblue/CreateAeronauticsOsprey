local remap = require('../common/remap')
local warn = require('../common/warn')

local have_printed_warning = false

local GraphDrawer = {}
GraphDrawer.__index = GraphDrawer

local function configureMonitor(monitor)
    local other_term = term.redirect(monitor)

    term.setGraphicsMode(true)

    local size_y, size_x = term.getSize(true)

    term.redirect(other_term)
    return size_x, size_y
end

local function calculateMinMaxY(self)
    if self.data == nil then
        return 0, 0
    end

    local min = 99999999
    local max = 0

    for _, data_set in pairs(self.data) do
        for k = math.max(1, #data_set.data - self.monitor_width), #data_set.data, 1 do
            local value = data_set.data[k]
            min = math.min(min, value)
            max = math.max(max, value)
        end
    end

    return min, max
end

local function drawDataSet(self, set, min_y, max_y)
    local color = set.color or colors.white

    local x = 0
    for k = math.max(1, #set.data - self.monitor_width), #set.data, 1 do
        x = x + 1
        local v = set.data[k]
        local y = math.ceil(remap(min_y, max_y, self.monitor_height, 0, v))
        term.setPixel(x, y, color)
    end
end

function GraphDrawer.new(monitor)
    local new = setmetatable({}, GraphDrawer)

    if not term.setGraphicsMode then
        if not have_printed_warning then
            warn('graph_drawer cannot function without the CC: Graphics mod installed, this class will do nothing.')
            have_printed_warning = true
        end

        return new
    end

    new.data = nil
    new.monitor = monitor
    new.min_y = nil
    new.max_y = nil

    new.monitor_height, new.monitor_width = configureMonitor(new.monitor)

    return new
end

function GraphDrawer:setData(data)
    self.data = data
end

function GraphDrawer:draw()
    if have_printed_warning then
        return
    end

    if self.data == nil then
        return
    end


    local min_y, max_y = self.min_y, self.max_y

    if min_y == nil or max_y == nil then
        local c_min_y, c_max_y = calculateMinMaxY(self)
        min_y = min_y or c_min_y
        max_y = max_y or c_max_y
    end

    local curs_x, curs_y = term.getCursorPos()
    local other_term = term.redirect(self.monitor)
    term.clear()

    for _, data_set in pairs(self.data) do
        drawDataSet(self, data_set, min_y, max_y)
    end

    term.setCursorPos(1, 1)
    term.write(string.format('Range: %.2f -> %.2f', min_y, max_y))

    term.redirect(other_term)
    term.setCursorPos(curs_x, curs_y)
end

function GraphDrawer:drawLoop(interval_s)
    local me = self
    return function ()
        while true do
            local success, error_s = pcall(function()
                me:draw()
            end)

            if not success then
                term.redirect(term.native())
                error(error_s)
            end

            sleep(interval_s)
        end
    end
end

return GraphDrawer

local UIElement = require('../common/UI/UIElement')
local TAU = math.pi * 2

---@class UICompassElement: UIElement
---@field background ccTweaked.colors.color
---@field foreground ccTweaked.colors.color
---@field window ccTweaked.Window
---@field bearing number
local UICompassElement = {}
UICompassElement.__index = UICompassElement
setmetatable(UICompassElement, UIElement)

local markers = {
    {
        bearing = TAU * 0 / 8,
        char = 'x',
    },
    {
        bearing = TAU * 1 / 8,
        char = '|'
    },
    {
        bearing = TAU * 2 / 8,
        char = 'z',
    },
    {
        bearing = TAU * 3 / 8,
        char = '|'
    },
    {
        bearing = TAU * 4 / 8,
        char = 'X',
    },
    {
        bearing = TAU * 5 / 8,
        char = '|'
    },
    {
        bearing = TAU * 6 / 8,
        char = 'Z',
    },
    {
        bearing = TAU * 7 / 8,
        char = '|'
    },
}

---@param ui_main UIMain
---@param x number
---@param y number
---@param width number
---@param height number
function UICompassElement.new(ui_main, x, y, width, height)
    local parent = UIElement.new(ui_main, x, y, width, height)
    local self = setmetatable(parent, UICompassElement)

    self.background = colors.brown
    self.foreground = colors.orange
    self.window = window.create(self.ui_main.monitor, self.x, self.y, self.width, self.height)
    self.bearing = 0

    return self
end

---@param text string
function UICompassElement:setText(text)
    self.text = text
end

function UICompassElement:createCompassString()
    local s = ''
    local width, _ = self.window.getSize()
    local width2 = width * 2
    local step = TAU / width2
    local marker_i = 0
    local current = -self.bearing - (TAU * 1 / 4)
    local loops = 0
    local marker_loops = 0

    if current < 0 then
        current = math.fmod(current, TAU) + TAU
    end

    repeat
        marker_i = marker_i + 1
        if marker_i > #markers then
            marker_i = marker_i % #markers
            marker_loops = marker_loops + 1
        end
    until markers[marker_i].bearing + (TAU * marker_loops) > current

    for _ = 1, width do
        current = current + step
        if current > (TAU * (loops + 1)) then
            loops = loops + 1
        end

        if current > (markers[marker_i].bearing + (TAU * marker_loops)) then
            s = s .. markers[marker_i].char
            marker_i = marker_i + 1

            if marker_i > #markers then
                marker_i = marker_i % #markers
                marker_loops = marker_loops + 1
            end
        else
            s = s .. ' '
        end
    end

    return s
end

function UICompassElement:setBearing(bearing)
    bearing = math.fmod(bearing, TAU)
    if bearing < 0 then
        bearing = bearing + TAU
    end
    self.bearing = bearing
end

function UICompassElement:draw()
    UIElement.draw(self)

    if not self.visible then
        return
    end

    local compass_string = self:createCompassString()

    self.window.setBackgroundColor(self.background)
    self.window.clear()
    self.window.setCursorPos(1, 1)
    self.window.setTextColor(self.foreground)
    self.window.write(compass_string)
end

return UICompassElement

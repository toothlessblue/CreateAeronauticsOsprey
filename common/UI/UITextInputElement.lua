local UIElement = require('../common/UI/UIElement')
local CallbackList = require('../common/callback_list')
local keycodeToChar = require('../common/keycode_to_char')

---@class UITextInputElement: UIElement
---@field background ccTweaked.colors.color
---@field focused_background ccTweaked.colors.color
---@field foreground ccTweaked.colors.color
---@field focused_foreground ccTweaked.colors.color
---@field text string
---@field window ccTweaked.Window
---@field on_return_callbacks CallbackList
local UITextInputElement = {}
UITextInputElement.__index = UITextInputElement
setmetatable(UITextInputElement, UIElement)

function UITextInputElement.new(ui_main, x, y, width, height)
    local parent = UIElement.new(ui_main, x, y, width, height)
    local self = setmetatable(parent, UITextInputElement)

    self.background = colors.gray
    self.focused_background = colors.lightGray
    self.foreground = colors.white
    self.focused_foreground = colors.black
    self.text = ''
    self.window = window.create(self.ui_main.monitor, self.x, self.y, self.width, self.height)
    self.on_return_callbacks = CallbackList.new()

    return self
end

function UITextInputElement:onTouch()
    self.ui_main:setFocused(self)
    self.ui_main:draw()
end

function UITextInputElement:onFocus(has_focus)
    UIElement.onFocus(self, has_focus)

    if has_focus then
        self.ui_main:activateInput()
    else
        self.ui_main.input_manager:activateDefaultConsumer()
    end
end

function UITextInputElement:draw()
    UIElement.draw(self)

    if not self.visible then
        return
    end

    self.window.setBackgroundColor(self.has_focus and self.focused_background or self.background)
    self.window.clear()
    self.window.setCursorPos(1, 1)
    self.window.setTextColor(self.has_focus and self.focused_foreground or self.foreground)
    self.window.write(self.text)
end

function UITextInputElement:onKey(keycode)
    UIElement.onKey(self, keycode)

    if keycode == keys.enter then
        self.on_return_callbacks:emit(self.text)
        self.ui_main:setFocused(nil)
    elseif keycode == keys.backspace then
        self.text = self.text:sub(1, -2)
        self.ui_main:draw()
    else
        local char = keycodeToChar(keycode)
        if char ~= nil then
            self.text = self.text .. char
            self.ui_main:draw()
        end
    end
end

return UITextInputElement

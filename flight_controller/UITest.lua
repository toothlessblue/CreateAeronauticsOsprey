local UIMain = require('../common/UI/UIMain')
local UITextElement = require('../common/UI/UITextElement')
local UITextInputElement = require('../common/UI/UITextInputElement')
local InputManager = require('input_manager')
local event_handler = require('../common/event_handler')

local input_manager = InputManager.new()

local ui_main = UIMain.new('monitor_2', input_manager)
local ui_label = UITextElement.new(ui_main, 1, 1, 15, 1)
ui_label.text = 'Hello world'
ui_label.background = colors.gray

local ui_text_input = UITextInputElement.new(ui_main, 1, 2, 15, 1)

table.insert(ui_main.elements, ui_label)
table.insert(ui_main.elements, ui_text_input)

ui_main:draw()

parallel.waitForAll(event_handler({
    monitor_touch = ui_main:getTouchEventHandler(),
    key = input_manager:getKeyEventHandler(),
    keyUp = input_manager:getKeyUpEventHandler()
}))

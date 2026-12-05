require('../common/save_load_table')
local config = require('setup')
local constants = require('constants')
local Winch = require('winch')
local modem = peripheral.wrap('bottom') --[[@as any]]
local event_handler = require('../common/event_handler')
local event_handlers = require('event_handlers')
modem.open(constants.modem_broadcast_channel)
modem.open(config['unique_modem_channel'])
require('../common/create_startup_entry')

local winch = Winch.new(config)

parallel.waitForAll(event_handler(event_handlers(config, modem, winch)), winch:getControlLoop())

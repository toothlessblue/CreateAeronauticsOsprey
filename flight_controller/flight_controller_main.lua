local nonce = require('../common/nonce_helper')

local left_modem = peripheral.wrap('left')
local right_modem = peripheral.wrap('right')

if left_modem == nil then error('Failed to get left modem') end
if right_modem == nil then error('Failed to get right modem') end

left_modem.open(1)
right_modem.open(1)

right_modem.transmit(1, 1, {call = 'setTargetAngle', target = 0, nonce = nonce:get()})

print(os.pullEvent('modem_message'))

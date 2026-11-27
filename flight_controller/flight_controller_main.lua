local nonce = require('../common/nonce_helper')

local left_modem = peripheral.wrap('left')
local right_modem = peripheral.wrap('right')

if left_modem == nil then error('Failed to get left modem') end
if right_modem == nil then error('Failed to get right modem') end

left_modem.open(1)
right_modem.open(1)

right_modem.transmit(1, 1, {call = 'setTargetAngle', target = math.pi / 4.0, nonce = nonce:get()})
right_modem.transmit(1, 1, {call = 'setPropellerSpeed', speed = 0.2, nonce = nonce:get()})
left_modem.transmit(1, 1, {call = 'setTargetAngle', target = math.pi / 4.0, nonce = nonce:get()})
left_modem.transmit(1, 1, {call = 'setPropellerSpeed', speed = 0.2, nonce = nonce:get()})

print(os.pullEvent('modem_message'))
print(os.pullEvent('modem_message'))
print(os.pullEvent('modem_message'))
print(os.pullEvent('modem_message'))

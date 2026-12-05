local constants = require('constants')

if not fs.exists(constants.config_file_path) then
    local config = {}
    local setup_helper = require('../common/setup_helper')

    setup_helper.getRedstoneRelays(config, { 'gearshift' }, 'right')

    setup_helper.getNPeripheralsOfType(
        config,
        2,
        'analog_transmission',
        'analog_transmission_names',
        'controlling winch speed'
    )

    setup_helper.getPeripheralType(config, 'rope_winch', 'rope_winch_name')
    setup_helper.getNumber(
        config,
        'unique_modem_channel',
        'Enter a modem channel that will be unique to this computer.'
    )

    table.save(config, constants.config_file_path)
end

return table.load(constants.config_file_path)

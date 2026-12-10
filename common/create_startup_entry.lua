local string_split = require('../common/string_split')

local current_program_path = shell.getRunningProgram()
local path_sections = string_split(current_program_path, '/')

local program_name = path_sections[#path_sections]

local startup_filepath = string.format('/startup/%s', program_name)

if not fs.exists(startup_filepath) then
    print('Installing startup entry for this program')

    fs.makeDir('/startup/')

    local file = fs.open(startup_filepath, 'w')

    if file == nil then
        error('Failed to open startup filepath')
    end

    file.write(string.format([[
shell.setDir('/')
shell.run('%s')
    ]], current_program_path))

    file.close()
end

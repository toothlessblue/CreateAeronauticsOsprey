return function(inputstr, seperator)
    if seperator == nil then
        seperator = '%s'
    end
    local t = {}
    for str in string.gmatch(inputstr, '([^' .. seperator .. ']+)') do
        table.insert(t, str)
    end
    return t
end

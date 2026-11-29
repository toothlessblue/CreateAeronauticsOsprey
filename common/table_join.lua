return function(...)
    local args = table.pack(...)

    local ret = {}

    for k, v in pairs(args) do
        if k ~= 'n' then
            if type(v) == 'table' then
                for kk, vv in pairs(table) do
                    if kk ~= 'n' then
                        table.insert(ret, vv)
                    end
                end
            else
                table.insert(ret, v)
            end
        end
    end

    return ret
end

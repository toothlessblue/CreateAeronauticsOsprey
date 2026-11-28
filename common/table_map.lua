return function(t, func)
    local ret = {}

    for k, v in pairs(t) do
        if k ~= 'n' then
            ret[k] = func(k, v)
        end
    end

    return ret
end

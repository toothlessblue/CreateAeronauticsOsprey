return function(t, func)
    local ret = {}

    for k,v in pairs(t) do
        ret[k] = func(k, v)
    end

    return ret
end

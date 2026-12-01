return function (a1, b1, a2, b2, v)
    if b1 - a1 == 0 then
        return 0
    end

    return a2 + ((b2 - a2) * (v - a1) / (b1 - a1))
end

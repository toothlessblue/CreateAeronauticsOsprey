return function(table, search)
    for k, v in pairs(table) do
        if search(v) then
            return k, v
        end
    end

    return nil
end

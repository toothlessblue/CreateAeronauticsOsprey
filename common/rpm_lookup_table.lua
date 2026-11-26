local lookup_table = require('../common/rpm_lookup_table_data')

return function(target)
    -- some shortcuts (for max/min speed)
    if target == 1 then
        return lookup_table[#lookup_table]
    end
    if target == 0 then
        return lookup_table[1]
    end

    -- binary search the lookup table

    local low = 1
    local high = #lookup_table

    while low <= high do
        local middle = math.floor((low + high) / 2.0)

        if lookup_table[middle].out == target then
            return lookup_table[middle]
        elseif lookup_table[middle].out > target then
            high = middle - 1
        else
            low = middle + 1
        end
    end
    
    if low > #lookup_table then
        return lookup_table[high]
    elseif math.abs(target - lookup_table[low].out) > math.abs(target - lookup_table[high].out) then
        return lookup_table[high]
    else
        return lookup_table[low]
    end
end

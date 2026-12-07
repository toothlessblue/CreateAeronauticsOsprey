return function(velocity_x, velocity_y, velocity_z, rotation_x, rotation_z)
    -- idk why but this needs to happen, probably to do with the orientation of the build in the sublevel
    rotation_z = -rotation_z

    local x1 = velocity_x * math.cos(rotation_z) - velocity_y * math.sin(rotation_z)
    local y1 = velocity_x * math.sin(rotation_z) + velocity_y * math.cos(rotation_z)
    local z1 = velocity_z

    local x2 = x1
    local y2 = y1 * math.cos(rotation_x) - z1 * math.sin(rotation_x)
    local z2 = y1 * math.sin(rotation_x) + z1 * math.cos(rotation_x)

    return x2, y2, z2
end

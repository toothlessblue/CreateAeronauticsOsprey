return function (...)
    local prev_color = term.getTextColor()
    term.setTextColor(colors.orange)
    print(...)
    term.setTextColor(prev_color)
end

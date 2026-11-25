local monitor = ({peripheral.find('monitor')})[1]

monitor.clear()

return {
    setScale = function(scale)
        if monitor == nil then return end

        monitor.setTextScale(scale)
    end,

    getLineCount = function()
        if monitor == nil then return 0 end

        local _,height = monitor.getSize()
        return height
    end,

    writeLine = function(text, line, foreground, background)
        if monitor == nil then return end

        foreground = foreground or colors.white
        background = background or colors.black

        monitor.setTextColor(foreground)
        monitor.setBackgroundColor(background)
        monitor.setCursorPos(1,line)
        monitor.clearLine()
        monitor.write(text)
    end,

    blitLine = function(text, line, foreground, background)
        if monitor == nil then return end

        foreground = foreground or string.rep('0', string.len(text))        
        background = background or string.rep('f', string.len(text))        

        monitor.setCursorPos(1, line)
        monitor.clearLine()
        monitor.blit(text, foreground, background)
    end,
}

local monitor = peripheral.find('monitor')

local main_window = window.create(monitor, 1,1,20,5)
main_window.setBackgroundColor(colors.green)
main_window.clear()

local sub_window = window.create(main_window, 1, 1, 15, 3)
sub_window.setBackgroundColor(colors.white)
sub_window.setTextColor(colors.black)
sub_window.clear()
sub_window.write("hello world")

monitor.clear()
main_window.redraw()
sub_window.redraw()

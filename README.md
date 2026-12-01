# Osprey Computercraft Software

This repo contains all of the software the computers on my
create aeronautics osprey requires to function properly.

## Required Mods

Every additional mod on top of Create/Aeronautics this build (and code)
requires to work.

- Just to look pretty:
    - [Create copycapts +](https://modrinth.com/mod/copycats)
        - Just for the boards to hide mechanics from the cabin area
    - [Create interiors](https://modrinth.com/mod/interiors)
        - You could also replace the pilot seats with normal seats


- Funtionality
    - [CC: Tweaked](https://modrinth.com/mod/cc-tweaked)
        - Obviously?

    - [CC: Graphics](https://modrinth.com/mod/cc-graphics)
        - Optional
        - I used this for displaying PID debug info

    - [Create: Avionics](https://modrinth.com/mod/create-avionics)
        - Project would not be possible without avionics 
        - But I'm not 100% sure it isn't AI slop. If you're reading this SolAstrius, 
          stop using emdashes.
        - Provides the following additional functions to aeronautics peripherals:
            - navigation_table.getBearing()
            - analog_transmittion.setSignal()
            - rope_winch.getLength()
                - Simulated provides no peripheral for rope_winch :(
            - velocity_sensor.getAxis()
                - could be removed by tweaking setup (ask user which sensor is detecting which axis) but
                  it's nice to have
            - gimbal_sensor.getGravity()
                - [as stated here](https://solastrius.github.io/CreateAvionics/peripheral/gimbal_sensor.html#v:getAngles) the gimbal sensor becomes unreliable for pitch/roll approaching +/- 90deg,
                  get_gravity provides a more reliable sense of down


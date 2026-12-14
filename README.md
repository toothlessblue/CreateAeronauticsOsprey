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
            - navigation_table.getHeading()
            - analog_transmission.setSignal()
            - rope_winch.getLength()
                - Simulated provides no peripheral for rope_winch :(
            - velocity_sensor.getAxis()
                - could be removed by tweaking setup (ask user which sensor is detecting which axis) but
                  it's nice to have
            - gimbal_sensor.getGravity()
                - [as stated here](https://solastrius.github.io/CreateAvionics/peripheral/gimbal_sensor.html#v:getAngles) the gimbal sensor becomes unreliable for pitch/roll approaching +/- 90deg,
                  get_gravity provides a more reliable sense of down

## Limitations / things that could be improved

The current system "guesses" how the aircraft can reach a target by setting the propeller speed and angle directly,
it would be better if the flight controller could be provided with a force/torque output that it would then
translate into a rotor speed and position. This would be better because, for example, when the aircraft is trying
to change 2 axis at the same time, it becomes extremely unstable because the 2 outputs clash. If I'm correct,
then with the proposed system these two targets could be combined into a single force which is translated into
rotor outputs. It would also allow smoothly interpolating between 2 flight modes with greater ease.

I'm not going to implement this because it would require a significant rewrite, and I've already put enough
energy into the project; and the aircraft is stable enough as-is so long as you're careful with your inputs.

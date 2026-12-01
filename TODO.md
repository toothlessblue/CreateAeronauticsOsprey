- [x] check distance detector aeronautics compat
    - it is not compatible

- [x] tail propeller for controlling pitch

- [x] engine controller (on/off)

- [x] startup sequence
    - ensure sub computers turned on
    - ensure sub computers are running by using marco command

- [x] continually ensure subsystem connectivity
    - [ ] link to warning system
        - [ ] prompt pilot for manual restart if computer is on and not responding
    - [x] give different subsystems criticality levels
        - [x] rotors most critical 
        - [x] tail rotor mid critical (could still fly without I think)
        - [x] winch not critical

I'm not happy with the implementation, I wrote half of it while drunk and I couldn't test as I write (editing code remotely),
it definitely could've been done better. But it works, it periodically checks the computers are still responding and will attempt
to turn them back on if it detects they're off

- [x] begin implementing flight controls
    - [ ] the flight control outputs are fucked up at extreme angles (aircraft at 90deg), needs debugging and fixing
        - check what the roll input does when aircraft facing downward

        ###FOR TOMORROW ME### - do this next
        - probably caused by getAngles being unreliable at +/- 90deg, figure out how it works and replace with getGravity()


    - [x] implement PID controllers
    - [ ] pilot mode switching 
        - [x] vtol mode
            - [ ] forward, backward, yaw
                - [ ] speed limit? adjustable via monitor?
            - [x] auto height hold
                - must detect when cannot reach height (upward velocity = 0, max propeller speed, not at target height)
            - [ ] auto land
            - [ ] pitch target option where aircraft can be pitched to any angle (this would be sick to show off)
        - [ ] raw heli mode
            - might be no purpose for this (except aerobatics)
            - pitch, roll, yaw
            - collective
        - [ ] taxi mode
            - minimal propeller speed (not enough to lift aircraft)
            - just for moving on a runway
        - [ ] flight mode
            - fly like plane
            - probably no autopilot systems for this mode, I think it would be harder to implement
    - [ ] keyboard controls

- [ ] fuel tank monitoring system

- [ ] winch!
    - this will be really cool
    - just has to be a simple rope connector on a winch 
    - give it power via engine
    - control via computer
        - can give it a target height by combining winch current length with altimeter

- [ ] warning system
- [ ] warning sounds
    - [ ] create playback helper
    - [ ] record and edit sounds
        - [ ] "terrain"
        - [ ] "altitude"
        - [ ] "pull up, pull up"
        - [ ] "maximum altitude, cannot reach target"
        - [ ] "Low fuel, x minutes remaining"
        - [ ] "Fuel level critical, land immediately"
        - [ ] "engine failure"
            - [ ] "overstressed"
            - [ ] "subsystem failure"
    - [ ] play warnings based on sensor readings

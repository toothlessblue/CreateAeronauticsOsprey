- [x] check distance detector aeronautics compat
    - it is not compatible

- [x] tail propeller for controlling pitch

- [x] engine controller (on/off)

- [x] startup sequence
    - ensure sub computers turned on
    - ensure sub computers are running by using marco command

- [ ] continually ensure subsystem connectivity
    - [ ] link to warning system
    - [ ] give different subsystems criticality levels
        - [ ] rotors most critical 
        - [ ] tail rotor mid critical (could still fly without I think)
        - [ ] winch not critical

- [ ] fuel tank monitoring system

- [ ] begin implementing flight controls
    - [ ] pilot mode switching 
        - [ ] vtol mode
            - [ ] forward, backward, yaw
                - [ ] speed limit? adjustable via monitor?
            - [ ] auto height hold
                - must detect when cannot reach height (upward velocity = 0, max propeller speed, not at target height)
            - [ ] auto land
        - [ ] raw heli mode
            - might be no purpose for this
            - pitch, roll, yaw
            - collective
        - [ ] taxi mode
    - [ ] keyboard controls
    - [ ] PID controllers

- [ ] warning system
    - [ ] use available peripherals for detections (like ASL)
        - advanced peripherals is not compatible :(

- [ ] winch!
    - this will be really cool
    - just has to be a simple rope connector on a winch 
    - give it power via engine
    - control via computer (maybe create subsystem to give it a target height)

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

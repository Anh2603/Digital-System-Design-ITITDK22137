# DE2 Cyclone II board 50 MHz oscillator. Used by both Quartus projects.
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
# NOTE: STEP and the CPU auto divider create additional internal clock paths.
# Check Timing Analyzer warnings; manual step mode is for educational demo only.

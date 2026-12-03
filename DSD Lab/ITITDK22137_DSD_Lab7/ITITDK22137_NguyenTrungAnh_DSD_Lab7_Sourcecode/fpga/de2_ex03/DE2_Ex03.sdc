# Primary oscillator on the original Terasic DE2 board: 50 MHz.
create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
# The CPU uses manually debounced STEP (and in E13 a divided RUN clock).
# These internally generated clocks may produce unconstrained-path warnings;
# review Quartus TimeQuest reports rather than claiming all paths are covered.
derive_clock_uncertainty

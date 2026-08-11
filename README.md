# FPGA Panning Display System
 
A custom Verilog-driven digital sign that pans scrolling text across a 4-digit 7-segment display, built for UT Austin's ECE316 (Digital Logic Design). Themed as a sample dessert menu for a Japanese café, cycling through four selectable items with pause and reset controls.
 
## Overview
 
This project implements a full hierarchical digital system in Verilog — from a top-level FSM controller down to a time-multiplexed 7-segment display driver — synthesized and verified entirely at the RTL level, then implemented on hardware with all timing constraints met.
 
A single push-button cycles through four display modes (**OUT (Sold Out)**, **TAIYAKI**, **DANGO**, **DAIFUKU**), each of which pans its text back and forth across the 4-digit display. A pause switch freezes the panning animation mid-scroll, and a reset switch turns the sign on/off and resets it back to the initial state. An onboard LED indicator lights up to show which of the four modes is currently active.
 
## Features
 
- **Hierarchical Verilog design** — a top-level module (`ad_sign_top`) integrating a controller FSM and a datapath, each built from smaller, independently-testable submodules
- **Edge-detected button input** — a dedicated `rising_edge_detector` module converts a raw, potentially-bouncy button signal into a clean single-cycle pulse
- **4-mode FSM controller** cycling through OFF → TAIYAKI → DANGO → DAIFUKU → OFF on each button press, with dedicated pause and reset handling
- **Custom character ROM and letter decoder** — a `string_rom` stores each dessert name as packed 4-bit letter codes, decoded on the fly by `letter_to_7segment` into 7-segment patterns
- **Bidirectional panning logic** — a `position_counter` walks the display window back and forth across each string, reversing direction at each end
- **Time-multiplexed 4-digit display driver** — a dedicated state machine (`time_mux_state_machine`) cycles through all four digit anodes fast enough to appear simultaneously lit
- **Clock-divider modules** (`clkdiv`) generate both the digit-multiplexing clock and the slow panning-rate clock from the board's 100 MHz clock
## Module Hierarchy
 
```
ad_sign_top
├── controller              — top-level FSM (OFF/mode selection, pause, reset)
│   └── rising_edge_detector — cleans up the raw button input
└── datapath                — display pipeline
    ├── clkdiv (x2)          — digit-mux clock + slow panning clock
    ├── string_rom           — stores each dessert name as packed letter codes
    ├── position_counter     — tracks and reverses panning position
    │   └── rising_edge_detector — converts slow clock into a clean tick
    ├── characters_select    — windows 4 letters out of the full string
    ├── letter_to_7segment   — decodes each letter into a 7-segment pattern
    └── time_mux_state_machine — cycles the 4 digit anodes and drives sseg output
```
 
## I/O
 
| Signal | Direction | Description |
|---|---|---|
| `clk` | input | 100 MHz board clock |
| `button` | input | Cycles through display modes |
| `pause` | input | Freezes the panning animation |
| `reset` | input | Turns the sign off / resets to initial state |
| `LED_out[3:0]` | output | One-hot indicator of the active mode |
| `an[3:0]` | output | Active-low anode select for the 4-digit 7-segment display |
| `sseg[6:0]` | output | Active-low segment pattern for the currently selected digit |
 
## Testing
 
Each submodule was independently verified with its own testbench (Controller, Position Counter, and Letter Decoder), followed by a full integration testbench covering five end-to-end scenarios: reset behavior, button-driven mode changes, pause/resume, and cycling back to OFF. All scenarios passed against their expected outputs.
 
## Synthesis & Timing Results
 
The design was synthesized and implemented with all user-specified timing constraints met, with **zero failing endpoints** at every stage:
 
| Stage | Worst Negative Slack (Setup) | Worst Hold Slack |
|---|---|---|
| Synthesis | 6.970 ns | 0.118 ns |
| Implementation | **7.115 ns** | 0.138 ns |
 
## Design Notes
 
- Letter encoding was reduced from 5 bits to 4 bits after determining that only the specific letters needed for the four dessert names required encoding, rather than the full alphabet.
- The rising-edge detector was reworked to emit a pulse only on the true rising edge of its input, rather than pulsing at the rate of an internally-instantiated slow clock, which had been causing timing errors in the panning logic.
## Team
 
Built by Keerthana Mangalpally and Sanvi Kumpatla for ECE316 at UT Austin.
 

# 8051 Keypad & 7-Segment Display Driver

An 8051 assembly program that scans a 4×4 matrix keypad and drives a 4-digit 7-segment display using an 8255 PPI.

## Features
- Scans 4×4 keypad using row-column method
- Drives multiplexed 7-segment display
- Includes debouncing and display blanking
- Simple shift register display buffer

## Hardware Used
- Intel 8051 microcontroller
- 8255 Programmable Peripheral Interface
- 4×4 matrix keypad
- 4-digit 7-segment display

## Assembly Code
The main program is in [`keypad_display.asm`](keypad_display.asm).

## How to Use
1. Assemble with an 8051 assembler (ASEM-51/Keil)
2. Load into an 8051 simulator (EdSim51/Proteus)
3. Connect 8255, keypad, and display as per standard wiring

## License
MIT

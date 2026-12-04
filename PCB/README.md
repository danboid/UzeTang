# UzeTang Board v1.0

A carrier PCB that turns a Sipeed **Tang Nano 20K** into a boxed console for
[UzeTang](https://github.com/danboid/UzeTang) and SNESTang, in the
[Uzebox 3D-printed case](https://github.com/Uzebox/uzebox/tree/master/cad/Enclosures/Uzebox/V2.0).

![UzeTang board](UzeTang-PCB.png)

- **Same outline and holes as the Uzebox V5.0 / Omega board:** 100 × 81 mm,
  M3 holes at (3, 3), (97, 3) and (55.14, 71.15), the two light-pipe holes and
  the four rubber-foot positions. The corners are rounded to a 3 mm radius,
  centred on the front mounting holes.
- **Same front panel:** both SNES sockets, the RESET and USER buttons and the
  power LED sit exactly where the Uzebox has them, so the case's button caps
  and light pipe line up.
- **Same SD socket in the same place** (Würth 693063020911 at (83.82, 52.07),
  card in from the back), wired with all six SD lines so SNESTang can use 4-bit
  SD mode as well as UzeTang's SPI mode.
- **Tang Nano 20K on two 1×20 female headers**, rotated so that its **HDMI
  socket faces the back of the case** (it overhangs the rear edge by about
  2 mm). Its USB-C faces the front, inside the case: use a short USB-C
  extension with a panel-mount end in the rear wall for power and flashing.
- **Removable ESP-12F** (Uzenet) on two 8-pin 2 mm receptacles, as on the
  Uzebox, with its own LD1117V33 regulator fed from the Tang's 5 V. The whole
  ESP section is optional.
- **Optional analog audio** on two RCA jacks, the same white and red jacks
  the Uzebox uses, each fed by a 1-bit DAC from the FPGA through a resistor
  and two capacitors. HDMI audio is unaffected. The whole audio section is
  optional.
- **Optional EXT expansion header** (J6, 2×10, 2.54 mm) with every Tang I/O
  pin the board doesn't use, plus 3.3 V, 5 V and GND.
- Everything is through-hole except the SD socket (the same SMD socket the
  Uzebox uses). Two-layer board, GND poured on both sides.

Coordinates in this file are Uzebox V5.0 board coordinates: mm from the
front-left corner, y towards the back.

## Files

| File | What it is |
|---|---|
| `UzeTang-Board.kicad_pro` / `.kicad_pcb` / `.kicad_sch` | KiCad 7 project (opens in KiCad 7 and later) |
| `UzeTang-Board.pretty/`, `UzeTang-Board.kicad_sym` | Project footprint and symbol libraries (referenced by `fp-lib-table` / `sym-lib-table`) |
| `UzeTang-Board.kicad_dru` | Custom design rules (see *DRC* below) |
| `ASSEMBLY.md` | Assembly guide, in stages with a test after each |
| `bom/UzeTang-Board-BOM-DigiKey.xlsx` | Digi-Key BOM; set the number of boards in F3 |
| `gerbers/` | Gerbers and drill file, ready to upload to a PCB fab |
| `docs/` | Renders of the copper layers, silkscreen and schematic |
| `gen/` | Scripts that generate everything (see *Regenerating*) |

## Pin assignments

| Function | Tang Nano 20K pin | Notes |
|---|---|---|
| SNES P1 latch / clock / data | 28 / 27 / 25 | Same as SNESTang and UzeTang; 4.7k pull-up on data |
| SNES P2 latch / clock / data | 29 / 26 / 30 | Same as SNESTang and UzeTang; 4.7k pull-up on data |
| SD CLK / CMD / DAT0 / DAT1 / DAT2 / DAT3 | 73 / 74 / 75 / 77 / 86 / 76 | 10k pull-ups on DAT0-DAT3 |
| RESET button | 71 | Active high, 10k pull-down (like the Tang's S1) |
| USER button | 72 | Active high, 10k pull-down (like the Tang's S2) |
| ESP-12F RXD (FPGA TX) / TXD (FPGA RX) | 48 / 49 | AVR USART0 TXD / RXD |
| ESP-12F RST | 31 | AVR PD3, as on the Uzebox; also pulled up to the ESP's 3.3 V |
| Power LED | - | From the Tang's 3.3 V through 330 Ω |
| Audio left / right (1-bit DAC) | 52 / 53 | Through the filters to J4 / J5 (optional) |
| EXT header (J6) | 15-20, 41, 42, 51, 54, 55, 56, 79, 80, 85 | Every other Tang I/O; see below |

SNES pads and the SD card run from the Tang's 3.3 V pins.

## Firmware changes

- **UzeTang:** no changes. The same bitstream (`uzetang.fs`, `uzetang-oss.fs`)
  runs on a bare Tang Nano 20K and on this board: `rtl/tang20k/uzetang.cst`
  holds both sets of pins. The board's RESET and USER buttons both reset the
  console, like the Tang's S1 and S2. The board's SD socket and the Tang's
  micro SD slot share the SPI signals, so use one card at a time. The ESP-12F
  is wired to the AVR's USART0 and PD3 (ESP reset), as on the Uzebox.
- **SNESTang:** in `nano20k.cst`, move the two buttons to 71 / 72 and the SD
  lines to the pins in the table above. Both stay active high, as on the
  Tang's own buttons.

## Analog audio (optional)

Two RCA jacks at the back carry line-level audio, alongside HDMI audio:

- **J4, white, left** sits exactly where the Uzebox has its AUDIO jack.
- **J5, red, right** sits where the Uzebox has its DC power jack. Seen from
  behind the console, white is on the left and red on the right.

Each channel is one FPGA pin driving a 1-bit sigma-delta DAC, then a 1k / 10 nF
low pass (corner about 16 kHz) and a 10 µF DC-blocking capacitor: three parts
per channel. The output is up to 3.3 V peak to peak, centred on 0 V after the
capacitor; that is a normal line level for a TV or amplifier input.

UzeTang drives both pins with the same mono Uzebox sound (it is a mono
console), the same signal it sends over HDMI. Stereo needs a core that
produces stereo, such as SNESTang if analog output were added to it: it would
use pins 52 and 53 the same way.

HDMI audio is unaffected: the DAC uses two spare header pins, and the FPGA
generates both outputs from the same samples.

Leave out J4, J5, R14, R15 and C10-C13 for a board without analog audio.

## EXT expansion header (optional)

J6 is a 2×10, 2.54 mm pin header at the front right, between the Tang and the
USER button, so a ribbon cable or a small add-on board can reach every FPGA
pin the board doesn't use. It is clear of the Tang's USB-C plug. Pin 1 (square
pad) is at the front left; odd pins are in the front row.

| J6 pin | Signal | J6 pin | Signal |
|---|---|---|---|
| 1 | 3.3 V | 2 | 5 V |
| 3 | Tang pin 15 | 4 | Tang pin 16 |
| 5 | Tang pin 17 | 6 | Tang pin 18 |
| 7 | Tang pin 19 | 8 | Tang pin 20 |
| 9 | Tang pin 41: **UART TX** (out) | 10 | Tang pin 42: **UART RX** (in) |
| 11 | Tang pin 51 | 12 | Tang pin 54 |
| 13 | Tang pin 55 | 14 | Tang pin 56 |
| 15 | Tang pin 79 | 16 | Tang pin 80 |
| 17 | Tang pin 85 | 18 | GND |
| 19 | GND | 20 | GND |

All signals are 3.3 V LVCMOS straight from the FPGA, with nothing in between:
don't connect 5 V logic to them. Some of them also go to parts on the Tang
Nano 20K itself, so check its schematic before using them:

- 15-20 drive the Tang's six onboard LEDs (lit when the pin is low).
- 79 drives the Tang's WS2812 RGB LED.
- 80 and 85 are shared with the Tang's own micro SD slot: leave that slot
  empty if you use them.

Pins 9 and 10 carry the console's serial port (the AVR's USART0: TXD0 out
on pin 9, RXD0 in on pin 10), the same one that goes to the ESP-12F socket.
Connect them crosswise to a 3.3 V serial device: J6 pin 9 to its RX, J6 pin
10 to its TX, and a GND pin (18-20) to its GND. TX goes to both places at
once. RX is pulled high and is combined with the ESP-12F's, so only one of
them should send at a time: unplug the ESP-12F to use J6. A device that holds
RX low for more than about 9 ms (for example, one that is switched off) is
ignored until RX goes high again, so it doesn't block the ESP-12F.

The 3.3 V and 5 V pins come from the Tang's supply (5 V is the USB-C supply),
so keep the load small.

If the ESP-12F or the analog audio parts aren't fitted, their pins (31, 48 and
49; 52 and 53) are free too, but they don't go to J6.

## Updating the ESP-12F firmware

The ESP-12F's serial port is wired only to the FPGA (pins 48 and 49), and its
GPIO0 is pulled high by R12, so on this board it always starts its normal
firmware. To flash new firmware, unplug the ESP-12F from its sockets and use
an ESP-12 programming adapter.

## Building one

The step-by-step [assembly guide](ASSEMBLY.md) builds the board in stages,
with a test after each. In short:

1. Order the PCB from the files in `gerbers/` (2 layers, 1.6 mm, any colour).
2. Solder the SD socket first (it is the only SMD part), then the low parts:
   resistors, ceramic capacitors, LED, buttons, then the taller parts.
3. Fit the two 1×20 female headers for the Tang Nano 20K. Plug the Tang in
   while soldering them so they stay straight. Mind the orientation: the
   silkscreen shows where the HDMI and USB-C ends go, and the HDMI end goes to
   the back edge.
4. The SNES sockets solder to pads on the front edge, as on the Uzebox.
5. ESP-12F (optional): solder the 2 mm male headers to the module, and the two
   2 mm receptacles, C6-C9 and R10-R13 to the board.
6. The LD1117V33 (U3) lies flat, tab down, with its body towards the back of
   the board: bend its legs down 90° so the hole in the tab lines up with the
   hole in the board, then solder it. An M3 screw and nut through the tab is
   optional. There is no top-side copper under the tab, which is connected to
   the 3.3 V output.
7. Analog audio (optional): R14, R15, C10-C13 and the two RCA jacks. The
   jacks' plastic pegs locate them; the barrels point out of the back edge.
8. EXT header (optional): J6, long pins up, square pad (pin 1) at the front
   left.

### Fitting the case

The case's back wall was built for the Uzebox's DC jack, mini-DIN and RCA
jacks. Cut or redesign the rear openings for:

- the Tang Nano 20K's **HDMI socket**, centred about 30 mm from the board's
  left edge. Its height depends on the headers: with standard 8.5 mm female
  headers the Tang's PCB sits about 11 mm above this board, and the HDMI
  socket is on top of it. Measure your assembled board before modelling the
  opening.
- a panel-mount **USB-C** extension (the Tang's USB-C faces the front inside
  the case).

If you fit the optional audio jacks, they reuse two of the Uzebox positions:

- the **left jack** (J4, white) is where the Uzebox has its AUDIO jack, so the
  existing opening fits. It is 0.2 mm to the right of the Uzebox position, to
  keep its locating peg clear of the Tang module's edge.
- the **right jack** (J5, red) is centred on the Uzebox DC jack's position
  (x = 7.62 mm). The DC jack's opening is a different shape, so it may need
  opening out to fit an RCA barrel.

The SD card slot and all the front-panel openings stay as they are. There is
about 22 mm of headroom above the PCB, enough for the Tang on 8.5 mm headers.

## DRC

Run DRC in KiCad's PCB editor. Expected results:

- No violations at all in KiCad 10.
- The SNES socket pads reach the front edge, exactly as on the Uzebox board.
  A rule in `UzeTang-Board.kicad_dru` sets the edge-clearance check to
  *ignore* for J1 and J2, which KiCad 10 honours. The KiCad 7 Python DRC in
  `gen/drc.py` still lists those 14 pads.

## Regenerating

The board, schematic and BOM are generated from `gen/design.py`, which holds
the part list, positions and nets. You can edit the KiCad files by hand, or
change `design.py` and regenerate:

```sh
# KiCad 7 (pcbnew Python module), Java 17+, Freerouting 1.9 and xvfb-run
python3 gen/make_footprints.py <uzebox-omega>/.../Uzebox_Omega.pretty UzeTang-Board.pretty  # only if footprints change
FREEROUTING=/path/to/freerouting.jar gen/route.sh   # place, autoroute, pour GND, DRC, schematic
python3 gen/check_netlist.py                       # schematic netlist == board netlist
python3 gen/make_bom.py                             # Digi-Key BOM
```

`route.sh` retries the autorouter until DRC reports no unconnected items.
`design.PREROUTES` holds one hand-placed +3V3 track that Freerouting keeps.

## Licence

CERN-OHL-S-2.0. The SNES, tactile switch, SD socket and LED footprints come
from the Uzebox Omega v1.5 KiCad project; the Tang Nano 20K pinout comes from
the MiSTeryShield20k project.

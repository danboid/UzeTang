# UzeTang Board v1.1

A carrier PCB that turns a Sipeed **Tang Nano 20K** into a boxed console for
[UzeTang](https://github.com/danboid/UzeTang) and SNESTang, NESTang and several
other UzeTang cores. See the list of bitstreams below.

![UzeTang board](UzeTang-v1.1-PCB.jpg)

- **Same outline and holes as the Uzebox V5.0 / Omega board:** 100 × 81 mm,
  M3 holes at (3, 3), (97, 3) and (55.14, 71.15), the two light-pipe holes and
  the four rubber-foot positions. The corners are rounded to a 3 mm radius,
  centred on the front mounting holes.
- **Same front panel:** both SNES sockets, the USER button and the power LED
  sit exactly where the Uzebox has them, so the case's button cap and light
  pipe line up. (v1.0 boards also have an unfitted RESET button position.)
- **Same SD socket in the same place** (Würth 693063020911 at (83.82, 52.07),
  card in from the back), wired for SPI mode (UzeTang) and 1-bit SD mode. DAT1
  and DAT2 only have pull-ups on v1.1: DAT2's old Tang pin (86) is one of the
  BL616 lines (see [Board versions](#board-versions)).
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
| `UzeTang-Board.kicad_pro` / `.kicad_pcb` / `.kicad_sch` | KiCad project. The board is saved by KiCad 10, so open the project in KiCad 10 or later |
| `UzeTang-Board.pretty/`, `UzeTang-Board.kicad_sym` | Project footprint and symbol libraries (referenced by `fp-lib-table` / `sym-lib-table`) |
| `UzeTang-Board.kicad_dru` | Custom design rules (see *DRC* below) |
| `ASSEMBLY.md` | Assembly guide, in stages with a test after each |
| `bom/UzeTang-Board-BOM-DigiKey.xlsx` | Digi-Key BOM; set the number of boards in F3 |
| `enclosure` | Experimental .3mf, .stl and .scad (OpenSCAD) files for the UzeTang 3D printed enclosure and USB cradle |
| `gerbers/`, `UzeTang-v1.1-gerbers.zip` | v1.1 gerbers and drill files, ready to upload to a PCB fab (the zip holds the same files) |
| `docs/` | Renders of the copper layers, silkscreen and schematic |
| `gen/` | Scripts that generate everything (see *Regenerating*) |

## UzeTang bitstreams

- [Gen Thang](https://github.com/danboid/genthang) - Mega Drive grade Blast Processing for your UzeTang
- [SNESTang](https://github.com/danboid/snestang) - Super Nintendo core
- [nanodeco](https://github.com/danboid/nanodeco) - UzeTang port of Jotego's Karnov, Chelnov and Wonder Planet MiSTer cores
- [nanogng](https://github.com/danboid/nanogng) - NanoGnG is a port of Jotego's jtgng Ghosts'n Goblins MiSTer core to the UzeTang
- [nanosys2](https://github.com/danboid/nanosys2) - Atari System 2 - Paperboy, 720, APB, Super Sprint MiSter core ports
- [nanotecmo](https://github.com/danboid/nanotecmo) - Rygar, Silk Worm, Gemini Wing and Back Fire MiSTer core ports
- [nanotrojan](https://github.com/danboid/nanotrojan) - Capcom's Trojan, MiSTer core port

## Pin assignments

| Function | Tang Nano 20K pin | Notes |
|---|---|---|
| SNES P1 latch / clock / data | 28 / 27 / 25 | Same as SNESTang and UzeTang; 4.7k pull-up on data |
| SNES P2 latch / clock / data | 29 / 26 / 30 | Same as SNESTang and UzeTang; 4.7k pull-up on data |
| SD CLK / CMD / DAT3 (CS) | 73 / 74 / 76 | 10k pull-up on DAT3 |
| SD DAT0 (MISO) | 54 | 10k pull-up (R3). The v1.0 PCB wires it to 75 instead: see [v1.0 boards](#v10-boards) |
| SD DAT1 | 77 | 10k pull-up (R5); UzeTang leaves this pin alone |
| SD DAT2 | - | 10k pull-up (R6) only. The v1.0 PCB also wires it to 86 |
| Not connected | 71, 75, 86 | Shared with the Tang's BL616 (see [Board versions](#board-versions)). v1.0 used 71 for an unfitted RESET button |
| USER button | 72 | Active high, 10k pull-down (like the Tang's S2) |
| ESP-12F RXD (FPGA TX) / TXD (FPGA RX) | 48 / 49 | AVR USART0 TXD / RXD |
| ESP-12F RST | 31 | AVR PD3, as on the Uzebox; also pulled up to the ESP's 3.3 V |
| Power LED | - | From the Tang's 3.3 V through 330 Ω |
| Audio left / right (1-bit DAC) | 52 / 53 | Through the filters to J4 / J5 (optional) |
| EXT header (J6) | 15-20, 41, 42, 51, 54, 55, 56, 79, 80, 85 | Every other Tang I/O; see below. J6 pin 12 (Tang pin 54) carries SD DAT0 |

SNES pads and the SD card run from the Tang's 3.3 V pins.

## Firmware changes

- **UzeTang:** the same bitstream (`uzetang.fs`, `uzetang-oss.fs`) runs on a
  bare Tang Nano 20K and on this board: `rtl/tang20k/uzetang.cst` holds both
  sets of pins. The board's USER button resets the console, like the Tang's S1
  and S2. The board's SD socket and the Tang's micro SD slot share the SPI
  signals, so use one card at a time. The ESP-12F is wired to the AVR's USART0
  and PD3 (ESP reset), as on the Uzebox. UzeTang reads the SD socket's DAT0 on
  pin 54, where the v1.1 board wires it.
- **SNESTang:** in `nano20k.cst`, move the USER button to 72 and the SD lines
  to the pins in the table above, with DAT0 on 54. SNESTang only drives DAT1
  and DAT2 high, so it doesn't need a pin for DAT2; R6 pulls it high. The
  button stays active high, as on
  the Tang's own buttons. Don't use pins 71, 75 or 86: they are also wired to
  the Tang's BL616.

## Board versions

The version is printed on the front, next to R8, and on the back.

- **v1.1:** SD DAT0 is on Tang pin 54 (also J6 pin 12), and the board leaves
  Tang pins 71, 75 and 86 unconnected. There is no RESET button (SW1) or R7:
  the USER button resets the console.
- **v1.0:** SD DAT0 is on Tang pin 75 and DAT2 on 86, and there are pads for
  an unfitted RESET button (SW1, R7) on pin 71. See [v1.0 boards](#v10-boards).

## v1.0 boards

Several Tang Nano 20K header pins are also wired, on the Tang itself, to the
BL616 chip that programs the FPGA over USB: 13, 71, 75, 76 and 86. Pin 75 is
the one that matters. The BL616 checks it when it powers up, and if it is
pulled high it starts in its own firmware-update mode instead of as the FPGA
programmer: `lsusb` shows `349b:6160 Bouffalo CDC DEMO` instead of
`0403:6010`, and openFPGALoader fails with `unable to open ftdi device`.

The v1.0 board wires pin 75 to the SD socket's DAT0, with R3 (10k) pulling it
up. So once R3 is fitted, the Tang can't be flashed while it is on the board.
Pins 76 and 86 have pull-ups too (R4, R6), but they don't affect the BL616.

UzeTang reads the SD socket's DAT0 on pin 54, where v1.1 wires it, so on an
unchanged v1.0 board the board's SD socket doesn't work; the Tang's own micro
SD slot does. There are two ways to use a v1.0 board:

- **As it is:** take the Tang off the board to flash it, and use the Tang's
  micro SD slot (leave the board's SD socket empty).
- **With a one-wire fix,** which makes it work like v1.1: the Tang can be
  flashed on the board and the board's SD socket works.

The fix takes the Tang's pin 75 off the board and moves DAT0 to pin 54:

1. Take the Tang off the board. Pin 75 is the third pin from the front
   (USB-C) end of the **right-hand** Tang socket. Desolder that one socket pin
   (solder sucker or wick) and push its contact out of the plastic, so the
   Tang's pin 75 no longer touches the board. The board's pad stays connected
   to DAT0, R3 and the SD socket. On a board still being built, pull the
   contact out of the header before soldering it.
2. On the underside, solder a short insulated wire from that empty pin 75 pad
   to socket pin 54: the eighth pin from the front end of the **left-hand**
   Tang socket.
3. Flash a current UzeTang bitstream (the same one v1.1 uses).

Check: with the Tang on the board, `lsusb` shows `0403:6010` and the Tang can
be flashed; a card in the board's SD socket loads.

After the fix, J6 pin 12 (Tang pin 54) carries SD DAT0, as on v1.1: don't use it for
anything else. Pin 71 (the unfitted RESET button, R7) is another BL616 line,
which is one more reason to leave SW1 and R7 out; UzeTang no longer reads it.
Pins 76 (SD CS) and 86 (DAT2) stay as they are: pull-ups on them were tested
and don't affect the BL616, and UzeTang no longer drives pin 86.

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
| 11 | Tang pin 51 | 12 | Tang pin 54: **SD DAT0** (v1.0: after the fix) |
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
   resistors, ceramic capacitors, LED, USER button, then the taller parts.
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

## Buying a pre-built board

You can buy an almost [fully built UzeTang board from PCBWay here](https://www.pcbway.com/project/shareproject/UzeTang_open_source_FPGA_games_console_a1ae22a1.html) but they don't
order components from AliExpress so you either have to solder the SNES controller
connectors yourself or you can mail them to PCBWay then they can solder them for you.

It's definitely advised to solder at least the SNES connectors yourself.

### 3D printed enclosure

It may be possible to use the official 3D printed Uzebox case with the UzeTang
if you solder the Nano directly into the PCB without using the headers.

It is recommended that you do use the socket headers for the Nano and so
if you want a case you can print the .3mf files in the enclosure directory.

The enclosure directory includes a 3D printable USB cradle to glue to the UzeTang
PCB to enable USB cables to be inserted and removed using an extension cable.

Read the UzeTang Assembly guide for advice printing the cradle.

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
change `design.py` and regenerate. Since v1.0 the board has been edited by
hand in KiCad 10 (silkscreen, logo and the v1.1 changes), and `route.sh`
would rebuild it from scratch and lose those edits, so now only use it to
start a new layout. `make_sch.py` and `check_netlist.py` run with KiCad 10's
Python module too, and rebuild the schematic from the current board:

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

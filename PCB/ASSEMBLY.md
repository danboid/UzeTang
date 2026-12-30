# UzeTang Board v1.1 assembly guide

This guide is for the UzeTang v1.1 board. For v1.0 boards, see [v1.0 boards](README.md#v10-boards).

This guide builds the UzeTang in stages. Each stage ends with a test, so a
fault shows up in the few parts you have just fitted rather than somewhere in
a finished board.

| Stage | What it adds | Needed? |
|---|---|---|
| [1](#stage-1-tang-nano-20k-headers-and-both-controller-ports) | Tang Nano 20K headers, both SNES controller ports | Yes |
| [2](#stage-2-power-led) | Power LED | Yes |
| [3](#stage-3-user-button-and-the-full-size-sd-socket-optional) | USER button, full-size SD socket | Optional |
| [4](#stage-4-mono-audio-out-optional) | Mono analog audio (white RCA jack) | Optional |
| [5](#stage-5-stereo-audio-out-optional) | Second audio channel (red RCA jack) | Optional |
| [6](#stage-6-uzenet-esp-12f-optional) | Uzenet (ESP-12F WiFi module) | Optional |
| [7](#stage-7-ext-expansion-header-optional) | EXT expansion header | Optional |

After stages 1 and 2 you have a working UzeTang console with two controller
ports and a power LED. It plays games from the Tang Nano 20K's own micro SD
slot and sends sound over HDMI. Stop there if that is all you need; the other
stages are independent of each other and can be added later.

Each stage's parts table gives the Digi-Key part numbers. The full list, with
quantities, is in [`bom/UzeTang-Board-BOM-DigiKey.xlsx`](bom/UzeTang-Board-BOM-DigiKey.xlsx),
grouped the same way; it can be pasted straight into DigiKey's BOM Manager.

Board details, pin assignments and case notes are in the [board README](README.md).

## Before you start

### Tools

- A temperature-controlled soldering iron with a fine tip, solder and flux.
  Flux is a must for the SD socket (stage 3), the board's only surface-mount
  part and also greatly helps for soldering the SNES controller sockets.
- Side cutters, tweezers and a multimeter.
- Solder flux.
- A USB-C cable and a computer with
  [openFPGALoader](../README.md#flashing) to flash the Tang Nano 20K.
- A HDMI TV or monitor and a [SNES controller](https://uzebox.org/wiki/Uzebox_FAQ#Where_can_I_buy_Uzebox_compatible_controllers?).

### Reading the board

- The **front** edge has the two SNES controller ports. The **back** edge has
  the HDMI cut-out and the RCA jacks. Left and right in this guide are as
  seen from the front, looking down on the top of the board, which is the
  side with the white part labels (the silkscreen).
- All parts go on the top of the board and are soldered underneath, except
  the SD socket, which is soldered on top.
- **Resistors** can go either way round. The values are 1% metal film parts
  with five colour bands:

  | Value | Bands | Used for |
  |---|---|---|
  | 4.75k (4.7k) | yellow violet green brown brown | R1, R2 |
  | 332 Ω (330 Ω) | orange orange red black brown | R9 |
  | 10.0k | brown black black red brown | R3–R8, R10–R13 |
  | 1.00k | brown black black brown brown | R14, R15 |

  Check them with a multimeter if in doubt: the colours are easy to misread.
- **Ceramic capacitors** (small, usually orange or blue) can go either way
  round. 100 nF ones are marked `104`, 10 nF ones `103`.
- **Electrolytic capacitors** (the cans: 10 µF and 220 µF) must go the right
  way round. The long leg is positive and goes in the **square pad**, next to
  the `+` on the silkscreen. The stripe on the can marks the negative leg and
  goes on the shaded half of the circle.
- Fit the lowest parts first (resistors, ceramic capacitors), then the taller
  ones, so each part sits flat while you solder it: the board rests on the
  part as you turn it over.

### Planning for the SD socket

The full-size SD socket J3 is optional (stage 3), but if you think you will
ever want it, **solder it first, before stage 1**, while the area around it is
empty. The instructions are in [stage 3, step 1](#3-1-sd-socket-j3). Its test
comes at the end of stage 3.

The SD socket is the only SMD component used by the UzeTang PCB.

### Bitstream

UzeTang's bitstream works on a bare Tang Nano 20K and on this board, so you
flash it once, at stage 1, and every later stage works with it. Use either of
the two files in the top folder of the UzeTang repository:

- `uzetang.fs`, built with the Gowin IDE, or
- `uzetang-oss.fs`, built with the open-source tools.

[Flashing](../README.md#flashing) in the main README explains how to write
it to the Tang Nano 20K.

## Stage 1: Tang Nano 20K headers and both controller ports

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| R1, R2 | 4.75k resistor | 2019-MF1/4DC4751F-ND | SNES data pull-ups |
| C1, C2 | 100 nF ceramic (`104`) | 478-3192-ND | Controller port supply |
| C5 | 220 µF electrolytic | 1572-1696-ND | 5 V supply; mind the polarity |
| J1, J2 | SNES controller socket, straight pins | – (AliExpress, as for the Uzebox) | Same sockets as the Uzebox |
| U1 | 2 × 1×20 female header, 2.54 mm | S7018-ND | Sockets for the Tang Nano 20K |
| – | Sipeed Tang Nano 20K | – (Sipeed / AliExpress) | With its male pin headers soldered |

Both ports are fitted in this stage. They are the same circuit, and testing
them together takes no longer than testing one.

### Steps

1. **R1 and R2** (4.75k). R1 is beside SNES P1, R2 beside SNES P2. Bend the
   legs, push the resistors flat onto the board, solder, then trim the legs.
2. **C1 and C2** (100 nF, `104`), beside R1 and R2.
3. **C5** (220 µF), to the left of the Tang, near its USB-C end. Long leg in
   the square pad by the `+`.
4. **J1 and J2**, the SNES sockets. As on the Uzebox, each socket sits against
   the front edge with its seven straight pins lying flat on the seven long
   pads on top of the board.

   It is much easier to solder the SNES sockets by placing the PCB and sockets
   into the lower part of the 3D printed case during soldering.

   It is recommended that you apply a thin layer of flux over all of the
   SNES connector pads before you position the connectors for soldering. This
   helps the solder stick to the pads.

   Having a SNES controller connected to the socket whilst soldering will prevent
   any of the sockets pins getting misaligned by the heat of the soldering iron.

   - Line the socket up so each pin is centred on its pad and the socket face
     is square to the board edge.
   - Solder one end pin, check the alignment again from the front and from
     above (reheat that pin to adjust it), then solder the other end pin and
     the rest.
   - Solder all seven pins, including the two unused ones in the middle: they
     hold the socket in place when controllers are plugged in and out.
5. **The Tang Nano 20K's pin headers.** If your Tang Nano 20K came without its
   male headers soldered, fit them now, pins pointing down from the side with
   the HDMI socket. Plug the headers into the two female headers first and use
   them as a jig, so the pins come out straight and the right distance apart.
6. **The two 1×20 female headers (U1).**
   - Plug them onto the Tang's pins, then put the Tang and headers into the
     board together. This keeps the headers straight and the right distance
     apart.
   - The Tang's **HDMI socket goes to the back edge**, over the `HDMI` outline
     on the silkscreen, and its **USB-C socket towards the front**, over the
     `USB-C` outline. The silkscreen's pin numbers (52, 53, 71 … on the left,
     GND, 3V3, 18 … on the right) match the labels on the Tang.
   - Turn the board over and solder one pin at each end of each header. Check
     the headers sit flat on the board, then solder the rest.
   - Lift the Tang out again for the checks below.

### Check before power

With the Tang Nano 20K out of its headers, use the multimeter on resistance or
continuity:

- **5V to GND** (the left header's `5V` and `GND` pads): no short. C5 charging
  from the meter can make it beep briefly, then the reading should climb.
- **3V3 to GND** (the right header's `3V3` and `GND` pads): no short.
- Look over every joint for bridges, especially between the SNES socket pads.

### Test 1: both controller ports

You need a micro SD card formatted as **FAT16** (FAT32 also works) with
`ControllerTester.uze` on it. Controller Tester is a Uzebox
tool; prebuilt .uze files are on the Uzebox wiki's
[Controller Tester](https://uzebox.org/wiki/Controller_Tester) page, and its
source is in the Uzebox repository under `demos/ControllerTester`.

1. Connect the Tang Nano 20K to your computer by USB-C and flash
   `uzetang.fs` or `uzetang-oss.fs`, on or off the board.

   See the [Flashing section of the UzeTang README](../README.md#flashing) for
   instructions on how to flash the UzeTang bitstream.
2. Put the micro SD card in **the Tang's own micro SD slot**.
3. Plug the Tang into the board: HDMI to the back.
4. Connect HDMI to the TV and plug a SNES controller into each port.
5. Power the Tang by USB-C.

Bootloader5 starts. With only one `.uze` on the card it loads Controller
Tester straight away; otherwise pick it in the menu with Up/Down and Start.

Controller Tester shows port 1 in the top half of the screen and port 2 in the
bottom half:

- Each half shows a controller when one is plugged in, and "no controller"
  when the port is empty. Unplug and replug each controller to check this.
- Press every button on each controller, including L, R, Select and Start.
  Each one should light up on screen while it is held, and only on its own
  port's half.

**Passed** if both ports detect their controller and every button works.

**If it fails:**

- **No picture:** take the Tang off the board and power it on its own. If
  there is still no picture, the problem is the Tang, its bitstream or the
  HDMI cable, not the board. On the Tang, LED1 blinks slowly when UzeTang is
  producing video and fast when it is not.
- **"No controller" on one port, or dead buttons:** check that port's socket
  pins, its pull-up resistor (R1 for P1, R2 for P2) and the header pins it uses
  (P1: Tang pins 25, 27, 28; P2: pins 26, 29, 30). The socket's outer pin, at
  the left end of each socket, is 3.3 V and should read 3.3 V to GND with the
  power on.
- **Port 1 and port 2 swapped:** the two ports are on the right pins only if
  the Tang is the right way round. HDMI must be at the back.

## Stage 2: power LED

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| R9 | 332 Ω resistor | 332XBK-ND | LED current |
| D1 | 3 mm green LED | 67-1056-ND | Under the case's light pipe |

### Steps

1. **R9** (332 Ω), just in front of the EXT header outline (J6) in the middle
   of the board.
2. **D1**, at the front edge between the two SNES ports.
   - The long leg (anode) goes in the hole marked `+`, on the left. The flat
     side of the LED's rim is the cathode, on the right.
   - Push it down onto the board, as on the Uzebox, so it sits under the
     case's light pipe. If your case needs it higher, check before you trim
     the legs.

### Test 2: power LED

Power the board by the Tang's USB-C. **Passed** if D1 lights. It is lit
whenever the Tang has power, whatever the bitstream does.

If it doesn't light, check D1 is the right way round and R9's joints.

### Stopping here

After stage 2 you have a complete minimal UzeTang. It loads games from the
Tang's own micro SD slot.

To get back to the game menu you can use the usual Uzebox soft reset in game
(Start + Select + Y + B), or fit the board's USER button, which resets the console.

## Stage 3: USER button and the full-size SD socket (optional)

This stage adds the board's full-size SD socket at the back, where the Uzebox
has it, and the USER button (SW2), which resets the console.

The board's SD socket and the Tang's micro SD slot share the same signals, so
**use only one card at a time**: once the board's socket is fitted, take the
card out of the Tang's slot.

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| J3 | SD socket, Würth 693063020911 (SMD) | 732-3816-1-ND | The only surface-mount part |
| R3, R4, R5, R6 | 10k resistor | 10.0KXBK-ND | SD card pull-ups |
| C3 | 10 µF electrolytic | P19607CT-ND | SD card supply; mind the polarity |
| C4 | 100 nF ceramic (`104`) | 478-3192-ND | SD card supply |
| R8 | 10k resistor | 10.0KXBK-ND | Button pull-down |
| SW2 | 6 mm tactile switch | 2223-TS02-66-43-BK-100-LCR-D-ND | USER (right) |

### Steps

#### 3-1. SD socket (J3)

Do this first if you can, before the parts around it (see
[Planning for the SD socket](#planning-for-the-sd-socket)).

It is recommended that you use a narrow gauge of solder wire, such as 0.3 mm,
and use a narrow, finely pointed soldering iron tip when soldering the SD socket.

1. Spread a thin layer of flux over the SD socket's pads.
2. Place the SD socket on its outline. It should gently lock into place.
3. Tack one corner shield tab, check that every signal pin sits on its pad,
   then solder the opposite shield tab.
4. Solder the row of signal pins along the front of the socket, one at a time,
   with a little solder. Check for bridges between pins with a magnifier and
   clean them up with flux and solder wick if needed.
5. Solder the remaining shield tabs.

#### 3-2. The rest

1. **R3–R6** (10k), the back group of four resistors in a column to the
   right of the Tang, beside the LD1117V33 outline (U3).
2. **R8** (10k), R8 is to the right of the USER button.
3. **C4** (100 nF), next to the SD socket.
4. **C3** (10 µF), next to C4. Long leg in the square pad by the `+`.
5. **SW2 (USER)**. Either way round that the pins fit is
   correct; press them in until they sit flat on the board.

### Test 3: board SD socket and buttons

1. Take the micro SD card out of the Tang's own slot.
2. Copy `ControllerTester.uze` and at least one game onto a full-size SD card
   (or a micro SD card in an adapter), formatted as FAT16 or FAT32. Put it in
   the board's SD socket, from the back.
3. Power on. **Passed so far** if Bootloader5's menu lists the files on the
   card. LED0 on the Tang flickers while the card is read.
4. **USER:** start a game, then press USER. The game should restart. Hold
   any controller button while pressing USER to get back to the menu.

**If it fails:**

- **"No card" or an empty menu:** check that the Tang's own slot is empty,
  then J3's signal pins for
  bridges and dry joints, then R3–R6.
- **The Tang can't be flashed while it is on the board** (openFPGALoader says
  `unable to open ftdi device`, and `lsusb` shows `Bouffalo CDC DEMO`): Tang
  pin 75 is being pulled high. The board leaves it unconnected, so look for a
  solder bridge between the right-hand socket's pin 75 and its neighbours, 74
  and 85.
- **The USER button does nothing:** check its pull-down, R8. With the power
  on, Tang pin 72 should read about 0 V to GND when the button is released
  and 3.3 V when it is pressed.

## Stage 4: mono audio out (optional)

HDMI already carries UzeTang's sound. This stage adds a line-level analog
output on the white RCA jack, for an amplifier or speakers. UzeTang is a mono
console, so this is all it needs.

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| R14 | 1.00k resistor | 1.00KXBK-ND | Filter |
| C10 | 10 nF ceramic (`103`) | 478-3178-ND | Filter |
| C12 | 10 µF electrolytic | P19607CT-ND | DC blocking; mind the polarity |
| J4 | RCA jack, white (CUI RCJ-043) | CP-1420-ND | AUDIO L, at the back |

### Steps

1. **R14** (1k), the one of the two resistors on the left of the Tang nearer
   the back.
2. **C10** (10 nF, `103`), the left one of the pair of small capacitors in
   front of those resistors.
3. **C12** (10 µF), just in front of the white jack's position, to the right of
   the Tang. Long leg in the square pad by the `+`.
4. **J4** (white), at the back edge to the right of the HDMI socket, on the
   `AUDIO L` outline. Its plastic pegs locate it and the barrel points out of
   the back edge. Solder its two large pins with plenty of heat.

### Test 4: mono audio

1. Connect the white jack to a line input on a hi-fi amplifier with an RCA
   cable. Turn the amplifier's volume down before you start.
2. Start a game with music and turn the volume up slowly.

**Passed** if the music plays cleanly through the amplifier, while HDMI sound
still works as before.

**If it fails:**

- **Silence:** check C12's polarity and the joints of R14, C10,
  C12 and J4. With a game playing, Tang pin 52 carries a fast pulse stream that
  a multimeter reads as roughly 1.6 V DC.

## Stage 5: stereo audio out (optional)

This adds the second channel on the red RCA jack. UzeTang sends the same mono
sound to both jacks, so this stage is mainly for SNESTang, which could send
real stereo on the same pins if analog output were added to it. SNESTang
doesn't have that yet.

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| R15 | 1.00k resistor | 1.00KXBK-ND | Filter |
| C11 | 10 nF ceramic (`103`) | 478-3178-ND | Filter |
| C13 | 10 µF electrolytic | P19607CT-ND | DC blocking; mind the polarity |
| J5 | RCA jack, red (CUI RCJ-042) | CP-1419-ND | AUDIO R, at the back left |

### Steps

1. **R15** (1k), the one of the two resistors on the left of the Tang nearer
   the front.
2. **C11** (10 nF, `103`), to the right of C10.
3. **C13** (10 µF), in front of the red jack's position. Long leg in the
   square pad by the `+`.
4. **J5** (red), at the back left corner on the `AUDIO R` outline. This is
   where the Uzebox has its DC power socket, so the case opening there may
   need opening out to fit an RCA barrel.

### Test 5: second channel

Repeat test 4 with the red jack, or with both jacks in a stereo amplifier.
**Passed** if the red jack plays the same sound as the white one: UzeTang's
sound is mono.

If it fails, check the same things as in test 4, for R15, C11, C13, J5 and
Tang pin 53.

## Stage 6: Uzenet (ESP-12F) (optional)

This stage adds a removable ESP-12F WiFi module, as on the Uzebox, with its
own 3.3 V regulator. UzeTang connects it to the AVR's serial port (USART0)
and reset line (PD3) the same way the Uzebox does, so Uzenet programs work
unchanged.

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| R10, R11, R12, R13 | 10k resistor | 10.0KXBK-ND | ESP-12F pull-ups (EN, RST, GPIO0, GPIO2) |
| C9 | 100 nF ceramic (`104`) | 478-3192-ND | ESP supply |
| C6, C7 | 10 µF electrolytic | P19607CT-ND | Regulator input and output; mind the polarity |
| C8 | 220 µF electrolytic | 1572-1696-ND | ESP supply; mind the polarity |
| U3 | LD1117V33 regulator, TO-220 | 497-1491-5-ND | Lies flat |
| – | 2 × 8-pin 2 mm female receptacle | 2057-2RS1-08-G-ND | Soldered to the board |
| – | 2 × 8-pin 2 mm male header | 952-2278-ND | Soldered to the ESP-12F |
| U2 | ESP-12F module | 1528-1438-ND | Plugs in; removable |

### Steps

1. **R10–R13** (10k), the front group of four resistors in a column to the
   right of the Tang.
2. **C9** (100 nF), located next to C8. Its reference designator isn't visible
   on v1.1. It is the smaller of the two capacitor footprints located along
   the inner edge of the ESP fooprint. Polarity doesn't matter for C9.
3. **C6 and C7** (10 µF), behind the regulator, and **C8** (220 µF), to the
   left of the ESP-12F outline. Long leg in the square pad by the `+` for all
   three.
4. **U3 (LD1117V33)**:
   - It lies flat on the board, metal tab down, with its body towards the
     back of the board and its legs towards the front.
   - Bend the three legs down 90° so the hole in the tab lines up with the
     hole in the board, then fit and solder it. Pin 1 goes in the square pad.
   - An M3 screw and nut through the tab are optional; there is no copper
     under the tab, and the tab is connected to the 3.3 V output.
5. **The two 8-pin 2 mm receptacles**, on the two rows of the ESP-12F
   outline. Solder one pin of each, check they are straight and flat, then
   solder the rest.
6. **The ESP-12F's headers.** Plug the two 2 mm male headers into the
   receptacles. Lay the ESP-12F on top, with its antenna end over the
   `ANTENNA` area at the right edge of the board, and solder its edge pads to
   the header pins, as on the Uzebox. Then lift the module off.

### Test 6a: regulator (ESP-12F unplugged)

1. With the ESP-12F out, power the board.
2. Measure from U3's middle pin (or its tab) to GND (U3's square pad).
   **Passed** if it reads 3.3 V (3.2–3.4 V).
3. Power off and plug in the ESP-12F, antenna end to the right. Power on
   again: the module's blue LED usually flashes briefly as it starts.

**If it fails:** check C6, C7 and C8's polarity and U3's joints. U3's right
pin should read 5 V.

### Test 6b: Uzenet

The ESP-12F needs the correct firmware installed to work with the UzeTang.
If you bought your Uzenet adapter from Uze or D3thAdd3r, it likely already
has the correct firmware installed. Otherwise you need to flash the correct
firmware using [UNTool](https://uzenet.us/roms.html).

1. Boot UzeboxPC then run **uzeconf** to configure your UzeNet WiFi.
2. Run **telnet** and connect to a telnet server.

**Passed** if the telnet session works.

UzeTang also copies everything the console sends to the ESP-12F to the Tang
Nano 20K's USB serial port. A serial terminal on your computer, set to the
program's baud rate (usually 115200), shows the AT commands going out, which
helps if this test fails.

## Stage 7: EXT expansion header (optional)

J6 brings out every Tang I/O pin the board doesn't use, plus 3.3 V, 5 V and
GND, for add-ons. UzeTang puts the console's serial port on it: J6 pin 9 is
TX (out) and pin 10 is RX (in), at 3.3 V. The other signal pins are unused.

The full pinout is in the [board README](README.md#ext-expansion-header-optional).

### Parts

| Ref | Part | Digi-Key part number | Notes |
|---|---|---|---|
| J6 | 2×10 pin header, 2.54 mm | S2011EC-10-ND | Long pins up |

### Steps

1. Fit J6 on its outline in front of the Tang, to the left of the USER
   button, with the long pins pointing up. Pin 1 is the square pad, at the
   front left.
2. Check that all of the pins are roughly level, The pins are often not held
   tightly so its recommended that you either wrap some tape or place some putty
   around the pins to keep them level whilst soldering.
3. Solder one pin at each end, check the header is square to the board, then
   solder the rest.

### Test 7: EXT header

With the board powered, measure to GND (J6 pins 18, 19 and 20):

- J6 pin 1: 3.3 V.
- J6 pin 2: 5 V.
- J6 pins 9 and 10 (serial TX and RX): about 3.3 V, the idle level.

**Passed** if all are right and no pins are bridged.

To test the serial port, connect a 3.3 V USB serial adapter: J6 pin 9 to the
adapter's RX, pin 10 to its TX, and GND to GND. A terminal on your computer
then shows what Uzenet programs send, as with the ESP-12F (unplug the ESP-12F
first, so only one device sends to the console). All the signal pins are
3.3 V logic, straight from the FPGA: never connect 5 V logic to them.

Alternately you could try using a USB UART adapter to send MIDI notes to
[UzeTracker](https://github.com/danboid/UzeTracker) using the [hairless MIDI/serial bridge](https://uzebox.org/wiki/UART#UART_MIDI).

## Finishing

The last step of buildng a UzeTang board is to attach the USB cradle.
If you have a short right angled USB C extension cable you can glue the USB
cradle beneath the Nano to provide the support required to enable cable insertion.

The cradle should only provide enough of a gap to let the cable beneath it without
any slack so that there it might provide some relief for the connector when cables
are removed.

The channel_height (cable gap) in the current cradle .scad file is 1.6 mm but I think
1.5 mm or 1.45 mm might provide a bit more grip for cable removal relief.

Ensure that you test the extension cable with your UzeTang before you glue the cradle.

<img src="UzeTang-USB-cradle.jpg" alt="UzeTang USB cradle" />

You may wish to print a [3D printed enclosure](README.md#3d-printed-enclosure) to protect your board.



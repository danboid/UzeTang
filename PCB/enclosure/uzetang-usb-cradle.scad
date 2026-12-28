// UzeTang USB-C cable cradle
//
// A small part glued to the UzeTang Board between the two Tang Nano 20K
// header sockets, under the Tang. It holds the socket end of the USB-C
// extension cable:
//
// - The back of the socket end sits in a pocket, which keeps it straight.
// - The pocket's back wall stops the socket end being pushed in when a
//   cable is plugged into it.
// - Behind the wall, the cable runs through a tight channel with ridges in
//   its roof, which grips it like a cable clamp. Pulling a plug out of the
//   socket end then pulls against the clamp, not the right-angled plug in
//   the Tang.
//
// Only the bottom of the cradle is glued, to the board. Nothing is glued to
// the cable or the headers.
//
// Fitting:
// 1. Plug the right-angled end into the Tang, put the Tang on the board and
//    lay the cable flat between the sockets, with the socket end where you
//    want it. Mark the board, then take the Tang off.
// 2. Lightly sand the bottom of the cradle. Put gel superglue (CA) or epoxy
//    on the bottom of the side walls and the two legs beside the channel,
//    keeping it away from the channel and the pocket.
// 3. Press the cradle down over the cable, with the socket end in the
//    pocket and its back against the wall. The tight channel pushes back, so
//    hold or weight it down until the glue has set.
//
// With my 66 mm USB extension cable, I glue the cradle so that the top end
// (the end nearest to the edge of the PCB) is parallel with the GND pin on the
// left row of Nano headers, the bottom end approx parallel with Nano pin 51.
//
// Printing: print it as modelled, bottom face down, no supports (the channel
// roof is a short bridge). PETG or PLA, 0.2 mm layers, 100% infill.
// Print test pieces first, at channel_height 1.6 and 1.8: the cable should
// need a firm press to seat, and shouldn't slide when you tug it.

// The .stl in the repo currently uses a channel_heoght of 1.6 mm.
//
// All sizes are in mm.

/* [Overall size] */
// Width across the gap between the two Tang sockets (about 17 mm)
width = 16.6;
// Height of the back wall above the board. Must stay under the Tang
height = 6.5;

/* [Socket end pocket] */
// The socket end is about 10 mm wide, 5 mm tall and 15 mm long
pocket_width = 10.5;
// How much of the back of the socket end sits in the pocket
pocket_length = 6;
// Side wall height. Lower than the socket end, so it never touches its top
pocket_wall_height = 4;

/* [Cable clamp] */
// Channel width (the cable is about 8 mm wide)
channel_width = 8.4;
// Channel height. Less than the cable's thickness (about 2 mm), so it grips
channel_height = 1.6;
// Length of the clamp along the cable (this is also the back wall's thickness)
clamp_length = 8;
// Ridges across the channel roof, for grip. Set ridge_height to 0 for none
ridge_height = 0.3;
ridge_pitch = 2;
// Chamfer where the cable enters and leaves, so the edges can't cut it
channel_edge_chamfer = 0.6;

/* [Feet] */
// Optional feet behind the clamp for extra glue area. 0 for none
foot_length = 0;
foot_height = 2;

/* [Hidden] */
$fn = 32;
side_wall = (width - pocket_width) / 2;
leg_width = (width - channel_width) / 2;
total_length = pocket_length + clamp_length;
assert(side_wall >= 2, "Pocket side walls are too thin: make width bigger or pocket_width smaller");
assert(leg_width >= 2.5, "Clamp legs are too thin: make width bigger or channel_width smaller");
assert(height - channel_height >= 3, "Clamp roof is too thin");
assert(height <= 7, "Taller than 7 mm: it may hit the underside of the Tang");
assert(pocket_width > channel_width, "The pocket must be wider than the channel, or the wall can't stop the socket end");

// Coordinates: x across the socket gap (centred), y along the cable
// (y = 0 is the front of the pocket, where the socket end comes out;
// the cable leaves at +y), z up from the board.
module cradle() {
    difference() {
        union() {
            // pocket side walls
            for (sx = [-1, 1])
                translate([sx > 0 ? pocket_width / 2 : -width / 2, 0, 0])
                    cube([side_wall, pocket_length + 0.01, pocket_wall_height]);
            // back wall and clamp
            translate([-width / 2, pocket_length, 0])
                cube([width, clamp_length, height]);
            // optional feet
            if (foot_length > 0)
                for (sx = [-1, 1])
                    translate([sx > 0 ? channel_width / 2 : -width / 2, total_length - 0.01, 0])
                        hull() {
                            cube([leg_width, 0.01, height * 0.6]);
                            translate([0, foot_length, 0]) cube([leg_width, 0.01, foot_height]);
                        }
        }
        // small chamfer on the pocket's top inside edges, to guide the socket end in
        for (sx = [-1, 1])
            translate([sx * pocket_width / 2, -1, pocket_wall_height])
                rotate([-90, 0, 0]) rotate([0, 0, 45])
                    cube([0.8, 0.8, pocket_length + 2], center = false);
        channel();
    }
    ridges();
}

// Channel through the clamp, with chamfers at both ends
module channel() {
    c = channel_edge_chamfer;
    translate([-channel_width / 2, pocket_length - 1, -1])
        cube([channel_width, clamp_length + 2, channel_height + 1]);
    for (end = [0, 1]) {
        y = pocket_length + end * clamp_length;
        hull() {
            translate([-channel_width / 2 - c, y - 0.01, -1])
                cube([channel_width + 2 * c, 0.02, channel_height + 1 + c]);
            translate([-channel_width / 2, y + (end == 0 ? c : -c), -1])
                cube([channel_width, 0.01, channel_height + 1]);
        }
    }
}

// Triangular ridges hanging from the channel roof, across the cable
module ridges() {
    if (ridge_height > 0) {
        c = channel_edge_chamfer;
        n = floor((clamp_length - 2 * c - 1) / ridge_pitch);
        start = pocket_length + (clamp_length - (n - 1) * ridge_pitch) / 2;
        for (i = [0 : n - 1])
            translate([-channel_width / 2, start + i * ridge_pitch, channel_height])
                rotate([0, 90, 0])
                    linear_extrude(channel_width)
                        polygon([[0, -ridge_height], [ridge_height, 0], [0, ridge_height]]);
    }
}

cradle();

// Staresso Mini (SP-200) Dosing Funnel
// Printed upside down (wide top rim on Z=0 bed) so no supports are needed.
//
// Cross-section (print orientation, Z=0 at build plate):
//   - Z = 0 .. funnel_h: cone narrowing inward at cone_angle (deg from horizontal)
//   - Z = funnel_h .. funnel_h + throat_h: vertical throat wall at basket_id for edge stiffness
//   - Z = funnel_h + throat_h: flat seating step resting on top of the basket rim
//   - Z = funnel_h + throat_h .. + skirt_depth: outer skirt wrapping outside basket_od

$fn = 128;

// --- Basket Dimensions (measure with calipers and adjust as needed) ---
basket_id = 37.0;          // Staresso Mini basket inner diameter (mm)
basket_od = 42.2;          // Staresso Mini basket outer rim diameter (mm)
fit_clearance = 0.4;       // Diametral clearance around basket_od (+0.2mm per side)

// --- Funnel Geometry ---
cone_angle = 60;           // Funnel wall angle from horizontal (deg; 60 deg = 30 deg from vertical)
funnel_h = 15.0;           // Height of the cone section (mm)
throat_h = 0.5;            // Vertical wall thickness at the bottom basket_id edge (mm)
wall_thickness = 2.4;      // Cone wall radial thickness at top rim (mm)

// --- Outer Skirt / Basket Groove ---
skirt_wall = 2.0;          // Radial thickness of the outer skirt wall (mm)
skirt_depth = 4.0;         // How far the skirt drops around the basket rim (mm)
lead_in_chamfer = 0.8;     // 45-deg chamfer at skirt entry for easy seating (mm)

// --- Derived Radii ---
r_in_bottom = basket_id / 2;
r_in_top = r_in_bottom + funnel_h / tan(cone_angle);
r_out_top = r_in_top + wall_thickness;

r_groove_in = (basket_od + fit_clearance) / 2;
r_groove_out = r_groove_in + skirt_wall;

z_seat = funnel_h + throat_h;
z_top = z_seat + skirt_depth;

// Sanity check: ensure outer skirt clears the inner hole
assert(r_groove_in > r_in_bottom, "basket_od + fit_clearance must be larger than basket_id");
assert(lead_in_chamfer < skirt_depth && lead_in_chamfer < skirt_wall, "lead_in_chamfer too large");

module dosing_funnel() {
    rotate_extrude(angle = 360)
        polygon(points = [
            [r_in_top, 0],
            [r_out_top, 0],
            [r_groove_out, z_seat],
            [r_groove_out, z_top],
            [r_groove_in + lead_in_chamfer, z_top],
            [r_groove_in, z_top - lead_in_chamfer],
            [r_groove_in, z_seat],
            [r_in_bottom, z_seat],
            [r_in_bottom, funnel_h]
        ]);
}

dosing_funnel();

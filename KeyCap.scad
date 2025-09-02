 // Parameters
top_width = 18;      // Top width in mm (standard 1u is ~18mm)
top_depth = 18;      // Top depth in mm (for non-square keys, e.g., 36 for 2u)
total_height = 9.5;  // Average height in mm (adjust for profile)
tilt_angle = 0;      // Tilt angle in degrees (positive for higher back, negative for higher front, e.g., 5 for R3 profile)
bottom_extra = 1;    // Extra width/depth per side at bottom for slant (mm)
dish_depth = 0.5;    // Depth of the top dish (set to 0 for flat)
text_str = "A";      // Text to display on top
text_size = 6;       // Font size
text_height = 0.5;   // Height of raised text (mm)
stem_cross_size = 4.0;  // Stem cross width (Cherry MX spec: ~4.0-4.1mm, adjust for tolerance)
stem_arm_width = 1.2;   // Stem arm thickness (Cherry MX spec: ~1.17-1.2mm)
stem_depth = 5.0;    // Depth of stem cavity from bottom (mm)
wall_thickness = 0;  // Wall thickness in mm (set >0 to hollow out, e.g., 1.2 for thin walls; 0 for solid)

// Module for stem cavity (Cherry MX compatible)
module stem_cavity() {
    translate([0, 0, -0.01]) {  // Slight overlap for clean difference
        cube([stem_cross_size, stem_arm_width, stem_depth * 2], center = true);
        cube([stem_arm_width, stem_cross_size, stem_depth * 2], center = true);
    }
}

// Module for keycap body (outer shape with tilt)
module key_outer() {
    bottom_width = top_width + 2 * bottom_extra;
    bottom_depth = top_depth + 2 * bottom_extra;
    
    // To create tilt, we'll use a polyhedron for precise control
    bw2 = bottom_width / 2;
    bd2 = bottom_depth / 2;
    tw2 = top_width / 2;
    td2 = top_depth / 2;
    
    // Calculate height offset based on tilt angle
    // Tilt around X-axis: back (positive Y) higher for positive angle
    tilt_offset = tan(tilt_angle) * td2;  // Max offset at edge
    
    // Bottom points (Z=0)
    bottom_points = [
        [-bw2, -bd2, 0], [bw2, -bd2, 0], [bw2, bd2, 0], [-bw2, bd2, 0]
    ];
    
    // Top points with tilt: front (negative Y) at total_height - tilt_offset, back at total_height + tilt_offset
    // This centers the average height at total_height
    top_points = [
        [-tw2, -td2, total_height - tilt_offset], [tw2, -td2, total_height - tilt_offset],
        [tw2, td2, total_height + tilt_offset], [-tw2, td2, total_height + tilt_offset]
    ];
    
    points = concat(bottom_points, top_points);
    faces = [
        [0,1,2,3],  // Bottom
        [7,6,5,4],  // Top
        [0,4,5,1],  // Front
        [1,5,6,2],  // Right
        [2,6,7,3],  // Back
        [3,7,4,0]   // Left
    ];
    
    polyhedron(points, faces);
}

// Module for inner cavity (for hollowing)
module key_inner() {
    if (wall_thickness > 0) {
        // Scale down dimensions by wall thickness
        inner_top_width = top_width - 2 * wall_thickness;
        inner_top_depth = top_depth - 2 * wall_thickness;
        inner_bottom_width = inner_top_width + 2 * bottom_extra;
        inner_bottom_depth = inner_top_depth + 2 * bottom_extra;
        
        // Similar to outer but starting from wall_thickness above bottom
        ibw2 = inner_bottom_width / 2;
        ibd2 = inner_bottom_depth / 2;
        itw2 = inner_top_width / 2;
        itd2 = inner_top_depth / 2;
        
        tilt_offset = tan(tilt_angle) * itd2;
        
        bottom_points = [
            [-ibw2, -ibd2, wall_thickness], [ibw2, -ibd2, wall_thickness],
            [ibw2, ibd2, wall_thickness], [-ibw2, ibd2, wall_thickness]
        ];
        
        top_points = [
            [-itw2, -itd2, total_height - tilt_offset - wall_thickness / cos(tilt_angle)],  // Approximate adjustment
            [itw2, -itd2, total_height - tilt_offset - wall_thickness / cos(tilt_angle)],
            [itw2, itd2, total_height + tilt_offset - wall_thickness / cos(tilt_angle)],
            [-itw2, itd2, total_height + tilt_offset - wall_thickness / cos(tilt_angle)]
        ];
        
        points = concat(bottom_points, top_points);
        faces = [
            [0,1,2,3],  // Bottom
            [7,6,5,4],  // Top
            [0,4,5,1],  // Front
            [1,5,6,2],  // Right
            [2,6,7,3],  // Back
            [3,7,4,0]   // Left
        ];
        
        polyhedron(points, faces);
    }
}

// Module for dished top (approximated, adjusted for tilt)
module dish() {
    if (dish_depth > 0) {
        translate([0, 0, total_height]) 
            rotate([tilt_angle, 0, 0])  // Align dish with tilted top
                translate([0, 0, dish_depth * 20]) 
                    scale([1, 1, 0.05]) sphere(r = top_width);
    }
}

// Module for adding text on top (adjusted for tilt)
module add_text() {
    translate([0, 0, total_height]) 
        rotate([tilt_angle, 0, 0])  // Align text with tilted top
            translate([0, 0, -0.01])  // Slight offset
                linear_extrude(text_height + 0.02) 
                    text(text_str, size = text_size, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// Generate the keycap
difference() {
    union() {
        difference() {
            key_outer();
            dish();  // Subtract dish from outer
        }
        add_text();  // Add text on top
    }
    key_inner();  // Subtract inner for hollow
    // Stem cavity from bottom (unchanged)
    translate([0, 0, stem_depth / 2]) stem_cavity();
}

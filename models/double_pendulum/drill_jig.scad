// アルミパイプ（OD 6.0mm）片側M3バカ穴あけ用ドリルジグ
// Drill Guide Jig for 6.0mm Aluminum Pipe (One-sided M3 clearance hole)
//
// 使い方:
//   - X=0 側端面（"< 10.5" 側）を定盤や机に当て、アルミパイプを差し込んで面一にすると、
//     パイプ端面からちょうど 10.5mm（bearing_housing の底付き面〜M3穴中心と一致）の位置に穴あけ可能。
//   - ドリルガイド穴はパイプ中心高さ（Z = 6.5mm）で止まるため、パイプ片側のみ穴あけしやすい。

$fn = 72;

// === 寸法設定 ===
jig_length = 30.0;          // 全長（X方向: 0 〜 30.0mm）
jig_width = 16.0;           // 幅（Y方向: ±8.0mm）
jig_height = 14.0;          // 本体高さ（Z方向: 0 〜 14.0mm）
chamfer = 1.0;              // 外周面取り量

rod_bore_d = 6.2;           // ロッド貫通穴径（OD 6.0mm + 0.2mm）
pipe_center_z = 6.5;        // ロッド中心高さ

edge_to_drill = 10.5;       // X=0 端面〜ドリル穴中心距離（bearing_housing の sleeve_base_z〜m3_z に一致）
drill_d = 3.4;              // ドリルガイド穴径（M3バカ穴 3.2〜3.3mm ドリル用）
boss_od = 9.0;              // ドリルガイド用ボス外径
boss_h = 6.0;               // ボス突出高さ（本体上面 Z=14.0 〜 Z=20.0mm）

module teardrop_bore(d, h, cap_ratio = 1.15) {
    r = d / 2;
    y_cap = r * cap_ratio;
    x_cap = r * sqrt(2) - y_cap;
    linear_extrude(height = h, center = true) {
        union() {
            circle(d = d);
            polygon([
                [-r * cos(45), r * sin(45)],
                [-x_cap, y_cap],
                [x_cap, y_cap],
                [r * cos(45), r * sin(45)]
            ]);
        }
    }
}

module chamfered_box(l, w, h, c) {
    // 8頂点・12辺を面取りした直方体（X: 0..l, Y: -w/2..w/2, Z: 0..h）
    hull() {
        for (dx = [c, l - c])
            for (dy = [-w / 2 + c, w / 2 - c])
                for (dz = [c, h - c])
                    translate([dx, dy, dz])
                        octahedron_chamfer(c);
    }
}

module octahedron_chamfer(c) {
    // hull() 用の45度面取り頂点プリミティブ
    polyhedron(
        points = [
            [ c,  0,  0], [-c,  0,  0],
            [ 0,  c,  0], [ 0, -c,  0],
            [ 0,  0,  c], [ 0,  0, -c]
        ],
        faces = [
            [0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4],
            [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]
        ]
    );
}

module drill_jig() {
    difference() {
        union() {
            // 1. 面取り直方体ボディ
            chamfered_box(jig_length, jig_width, jig_height, chamfer);

            // 2. ドリルガイド用ボス（上面 Z=jig_height から立ち上げ）
            translate([edge_to_drill, 0, jig_height - 1.0])
                cylinder(d = boss_od, h = boss_h + 1.0);
            // ボス上端面取り
            translate([edge_to_drill, 0, jig_height + boss_h - 0.5])
                cylinder(d1 = boss_od, d2 = boss_od - 1.0, h = 0.5);

            // 3. 基準端面（X=0 側）を示す刻印 "<10.5"
            translate([21.5, 0, jig_height - 0.05])
                linear_extrude(height = 0.45)
                text("<10.5", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
        }

        // A. 横方向ロッド貫通穴（X軸方向・上端カットティアドロップ）
        translate([jig_length / 2, 0, pipe_center_z])
            rotate([90, 0, 90])
            teardrop_bore(rod_bore_d, jig_length + 2.0);

        // B. 垂直ドリルガイド穴（ボス上端〜パイプ中心高さまで）
        translate([edge_to_drill, 0, pipe_center_z])
            cylinder(d = drill_d, h = (jig_height + boss_h) - pipe_center_z + 1.0);
    }
}

drill_jig();

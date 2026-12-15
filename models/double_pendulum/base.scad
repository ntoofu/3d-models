// ベース取り付けパーツ（支柱フランジマウント / Base Mount）
// Base Mount Flange for Vertical Pillar (Ø6mm Aluminum Pipe, 25mm insertion)
//
// 印刷姿勢（デフォルト）:
//   Z=0 側（底面）: フランジ底面をビルドプレートへ接地（Z軸＝支柱軸で垂直造形）
//   -Y 側（背面） : パイプ底付き面（Z=4.0mm）から 10.5mm 上（Z=14.5mm）に M3×8mm 固定ネジ穴
//   底面中央貫通穴: 将来のパイプ内配線通し用 Ø4.5mm（パイプ内径4.9mm・外径6.0mmの底付き段差を維持）
//   四隅取付穴    : 30×30mm ピッチ、Ø4.5mm（M4 ボルト／木ネジ／M3＋ワッシャー対応）

$fn = 72;

// === 調達部材・クリアランス設定 ===
pipe_od = 6.0;              // アルミパイプ外径
sleeve_id = 6.2;            // パイプ差し込み穴径（+0.2mm）
insert_depth = 25.0;        // 支柱差し込み深さ（README 準拠）
wire_hole_d = 4.5;          // 底面中央の配線貫通穴径（パイプ内径4.9mm以下で底付き段差を確保）

// フランジ寸法（木の板・ケース天板へ 4点固定）
flange_size = 44.0;         // 正方形フランジ一辺（X, Y = ±22.0mm）
flange_r = 5.0;             // 四隅アール
flange_h = 4.0;             // フランジ板厚（パイプ底付き面 Z = 4.0mm）
mount_pitch = 30.0;         // 取付穴ピッチ（±15.0mm、4箇所）
mount_hole_d = 4.5;         // 取付穴径（M4ボルト／木ネジ兼用）

// ソケット・補強リブ寸法
socket_od = 12.8;           // ソケット外径（肉厚 3.3mm）
socket_top_chamfer = 0.8;   // 差し込み口の上端面取り
rib_h = 12.0;               // ガセットリブ高さ（Z = 4.0 〜 16.0mm）
rib_r_reach = 13.0;         // 中心からのリブ張り出し半径（120度均等配置）
rib_w = 3.2;                // リブ厚み

// M3 固定ネジ（drill_jig の 10.5mm 基準穴に対応 → 底付き面 Z=4.0 から 10.5mm = Z=14.5mm）
m3_z = flange_h + 10.5;     // 14.5mm
m3_tap_d = 2.5;             // M3タッピング下穴径
m3_face_y = -6.2;           // -Y側フラット座面位置（パイプ中心から 6.2mm、M3×8mm対応）

// === 導出寸法 ===
total_h = flange_h + insert_depth; // 29.0mm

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

module rounded_square_plate(size, h, r) {
    linear_extrude(height = h) {
        offset(r = r)
            square([size - 2 * r, size - 2 * r], center = true);
    }
}

module gusset_rib(r_inner, r_outer, h, w) {
    // +X 方向に張り出す三角ガセットリブ（Z = flange_h 上面から）
    rotate([90, 0, 0])
        linear_extrude(height = w, center = true)
            polygon([
                [r_inner, 0],
                [r_outer, 0],
                [r_inner, h]
            ]);
}

module base_mount() {
    difference() {
        union() {
            // 1. フランジプレート
            rounded_square_plate(flange_size, flange_h, flange_r);

            // 2. 支柱ソケット円筒（Z = 0 〜 total_h）
            cylinder(d = socket_od, h = total_h);

            // 3. 補強ガセットリブ（120度均等配置：90°, 210°, 330°、四隅ネジ穴と非干渉）
            for (ang = [90, 210, 330]) {
                rotate([0, 0, ang])
                    translate([0, 0, flange_h])
                    gusset_rib(socket_od / 2 - 1.5, rib_r_reach, rib_h, rib_w);
            }

            // 4. -Y側 M3 ボス周りのフラット受け台（座面 Y = -6.2mm を確保しつつ下部を45°テーパーで支える）
            hull() {
                translate([0, m3_face_y + 2.0, m3_z])
                    rotate([90, 0, 0])
                    cylinder(d = 6.6, h = 4.0, center = true);
                translate([0, -socket_od / 2 + 1.0, flange_h])
                    cube([6.6, 2.0, 0.2], center = true);
            }
        }

        // -Y側 M3 座面を Y = m3_face_y (-6.2mm) でフラットカット（M3×8mm 用、幅9mmでリブに非干渉）
        translate([-4.5, m3_face_y - 10, flange_h])
            cube([9.0, 10, total_h]);

        // A. 支柱パイプ差し込み穴（Z = flange_h 〜 total_h + 1.0、上端面取り付き）
        translate([0, 0, flange_h])
            cylinder(d = sleeve_id, h = insert_depth + 1.0);
        translate([0, 0, total_h - socket_top_chamfer])
            cylinder(d1 = sleeve_id, d2 = sleeve_id + 2 * socket_top_chamfer, h = socket_top_chamfer + 0.2);

        // A2. 底面中央の配線通し貫通穴（Z = -0.5 〜 flange_h + 0.5、Ø4.5mm）
        translate([0, 0, -0.5])
            cylinder(d = wire_hole_d, h = flange_h + 1.0);

        // B. -Y側 M3 タッピング下穴（Z = 14.5mm、上端カットティアドロップ）
        translate([0, m3_face_y + 2.0, m3_z])
            rotate([90, 0, 0])
            teardrop_bore(m3_tap_d, 8.0);

        // C. 四隅の取付穴（30×30mm ピッチ、Ø4.5mm）
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * mount_pitch / 2, sy * mount_pitch / 2, -0.5])
                cylinder(d = mount_hole_d, h = flange_h + 1.0);
        }
    }
}

base_mount();

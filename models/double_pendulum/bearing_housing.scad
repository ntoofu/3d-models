// 共通軸受けパーツ（主軸・関節兼用）
// Common Bearing Housing for Double Pendulum (Main Axis & Joint Axis)
//
// 印刷姿勢（デフォルト）:
//   Z=0 側（底面）: ベアリング保持部（Y軸方向貫通、底面フラット）
//   Z+ 側（上向き）: アルミパイプ差し込み用の二重筒構造（サポート不要で垂直造形）
//   M3ネジ止め方向: -Y側（背面）のみ肉厚ボス＋タッピング下穴を貫通。パイプ片側のバカ穴を通し、
//                   ネジ先端でパイプ内壁を反対側の無傷な外殻内壁へ押し付けて固定（M3×8mm推奨）

$fn = 72;

// === 調達部材・クリアランス設定 ===
pipe_od = 6.0;              // アルミパイプ外径
pipe_id = 4.9;              // アルミパイプ内径

sleeve_id = 6.2;            // 外殻内径（パイプ外径 +0.2mm）
sleeve_od = 10.4;           // 外殻外径（肉厚 2.1mm にスリム化）
core_od = 4.8;              // インナーコア外径（パイプ内径 -0.1mm）
core_length = 7.0;          // インナーコア高さ（M3ネジ位置より手前で止め、ネジ穴なし）
core_chamfer = 0.8;         // インナーコア先端の挿入用面取り
insert_depth = 16.0;        // パイプ差し込み深さ

m3_tap_d = 2.5;             // M3タッピング下穴径（外殻 -Y側のみ）
m3_boss_d = 7.8;            // -Y側M3ネジ部の局部肉厚ボス径
m3_boss_seat_y = -5.8;      // -Y側ネジ頭座面のY座標（内壁 -3.1mm から 2.7mm のタップ代確保）

bearing_od = 10.0;          // 694ZZ ベアリング外径
bearing_fit_od = 9.95;      // ハウジング圧入内径（10.15mmから引き締め、ガタ・抜け防止の軽圧入仕様）
bearing_w = 4.0;            // 694ZZ ベアリング幅
shim_gap = 0.8;             // 複列ベアリング間の外輪スペーサーリブ幅（極薄シム用空間）
center_flange_id = 7.8;     // 中央リブ内径（外輪のみ受け、内輪・M4ボルトと非接触）

housing_od = 15.6;          // ベアリングハウジング外径
housing_flat_cut = 0.8;     // ビルドプレート接地用の底面フラットカット量
bearing_wall_top = 1.8;     // ベアリングティアドロップ頂点〜パイプ底面間の肉厚

// === 導出寸法 ===
housing_w = bearing_w * 2 + shim_gap;  // 8.8mm
bearing_center_z = housing_od / 2 - housing_flat_cut;  // 7.0mm
bearing_teardrop_top_z = bearing_center_z + (bearing_fit_od / 2) * 1.15; // ~12.72mm
sleeve_base_z = bearing_teardrop_top_z + bearing_wall_top; // ~14.52mm
total_height = sleeve_base_z + insert_depth; // ~30.52mm
m3_z = sleeve_base_z + 10.5; // コア上端(7.0mm)より十分上に配置

module teardrop_bore(d, h, cap_ratio = 1.15) {
    // 横向き円筒穴の頂点垂れ防止用・上端カットオフ付きティアドロップ断面（45度オーバーハング）
    // 2D の +Y 方向が頂点になるため、rotate([90, 0, ...]) で Z+ 向きになる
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

module bearing_housing() {
    difference() {
        union() {
            // 1. ベアリングハウジング外殻と二重筒への滑らかな移行ネック
            hull() {
                // ベアリングハウジング部（Y軸方向）
                intersection() {
                    translate([0, 0, bearing_center_z])
                        rotate([90, 0, 0])
                        cylinder(d = housing_od, h = housing_w, center = true);
                    // 底面 Z >= 0 にクリップ
                    translate([0, 0, 50])
                        cube([100, 100, 100], center = true);
                }
                // パイプ受け基部
                translate([0, 0, sleeve_base_z])
                    cylinder(d = sleeve_od, h = 2.0);
            }

            // 2. 二重筒・外殻（Z+ 方向へ立ち上げ・スリム化）
            translate([0, 0, sleeve_base_z])
                cylinder(d = sleeve_od, h = insert_depth);

            // 3. -Y 側 M3 ネジ部の局部肉厚ボス（下側は45度テーパーでサポート不要に繋ぐ）
            hull() {
                translate([0, 0, m3_z])
                    rotate([90, 0, 0])
                    cylinder(d = m3_boss_d, h = abs(m3_boss_seat_y));
                translate([0, 0, m3_z - m3_boss_d * 0.65])
                    cylinder(d = sleeve_od, h = 1.0);
            }
        }

        // A. パイプ差し込み用の中空円筒ポケット
        translate([0, 0, sleeve_base_z])
            cylinder(d = sleeve_id, h = insert_depth + 0.1);

        // B. M3 ネジ座面のフラットカット（-Y 背面側・y = m3_boss_seat_y より外をカット）
        translate([0, m3_boss_seat_y - 5, m3_z])
            cube([m3_boss_d + 4, 10, m3_boss_d + 4], center = true);

        // C. 複列ベアリング用ボア
        // 入り口に膜が残らないよう、Y軸外側は十分大きく(15mm)貫通カットする
        translate([0, 0, bearing_center_z])
            rotate([90, 0, 0]) {
                // +Y 側ベアリングポケット（+Yはrotate後 -Z 方向）
                translate([0, 0, -(shim_gap / 2 + 7.5)])
                    teardrop_bore(bearing_fit_od, 15.0);
                // -Y 側ベアリングポケット（-Yはrotate後 +Z 方向）
                translate([0, 0, shim_gap / 2 + 7.5])
                    teardrop_bore(bearing_fit_od, 15.0);
                // 中央リブ貫通穴（M4ボルト・内輪・シム逃げ）
                teardrop_bore(center_flange_id, shim_gap + 0.4);
            }

        // D. 外殻 -Y 側のみの M3 タッピング下穴（上端カットティアドロップ・+Y 側は完全無穴）
        let(h_tap = abs(m3_boss_seat_y) - sleeve_id / 2 + 2)
        translate([0, -(sleeve_id / 2 - 0.4 + h_tap / 2), m3_z])
            rotate([90, 0, 0])
            teardrop_bore(m3_tap_d, h_tap);
    }

    // 4. インナーコア（短尺・ネジ穴なし・先端面取り）
    translate([0, 0, sleeve_base_z - 0.5])
        cylinder(d = core_od, h = core_length + 0.5 - core_chamfer);
    translate([0, 0, sleeve_base_z + core_length - core_chamfer])
        cylinder(d1 = core_od, d2 = core_od - core_chamfer * 1.2, h = core_chamfer);
}

bearing_housing();

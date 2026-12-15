// 長手バランスウエイト兼磁石ホルダー（CW_XZ）
// Longitudinal Counterweight & Magnet Holder for First Rod Long Arm (140mm side)
//
// 印刷姿勢（デフォルト）:
//   Z=0 側（底面）: +Y側（前面）をフラットにしてビルドプレートへ接地（前面は完全無穴）
//   Z+ 側（上面） : -Y側（背面：M3ネジ止め・ネオジム磁石埋め込みを集約、幅を抑えるため上面エッジはアール無し）
//   Z=12.2mm 完了時: 印刷を一時停止（ポーズ）し、Ø12.7×3.0mm ネオジム磁石を埋め込んで再開
//   X軸方向        : -X側がパイプ差し込み口（深さ13.7mm）、+X側が同軸M4直タップ軸（長さ8.3mm、外端R3面取り）

$fn = 72;

// === 調達部材・クリアランス設定 ===
layer_h = 0.2;              // 積層ピッチ（捨て層 1層分）
pipe_od = 6.0;              // アルミパイプ外径
sleeve_id = 6.2;            // パイプ差し込み穴径（+0.2mm）
sleeve_od = 10.4;           // パイプ外殻基準径（main_hub / bearing_housing と統一）
front_flat_cut = 0.5;       // ビルドプレート接地用の底面フラットカット量
insert_depth = 13.7;        // パイプ差し込み深さ（X = 0 〜 13.7mm）

// M3 固定ネジ（drill_jig の 10.5mm 基準穴に対応 → 底付き面 X=13.7 から 10.5mm = X=3.2mm）
m3_x = insert_depth - 10.5; // 3.2mm（-X端面との距離。M3下穴手前肉厚1.95mm）
m3_tap_d = 2.5;             // M3タッピング下穴径
m3_boss_d = 6.2;            // M3ざぐり幅（ナベ小ネジ頭径5.5mm向け、-X端まで開放したC字スロット、〜X=6.3mm）
m3_boss_top_offset = 6.2;   // パイプ中心からのZ+突出量（main_hub と統一、M3×8mm対応）

// ネオジム磁石埋め込みポケット（-Y側 = Z+側内部に内蔵）
magnet_d = 12.7;            // 磁石外径
magnet_h = 3.0;             // 磁石厚み（想定3.0mm）
magnet_fit_d = 13.0;        // ポケット内径（+0.3mm）
magnet_fit_h = 3.2;         // ポケット高さ（+0.2mm余裕）
magnet_top_wall = 0.8;      // -Y側（Z+上面）の壁厚（4層分）
magnet_x = 13.9;            // M3ざぐり（〜6.3mm）と1.1mm壁を隔てて配置（X = 7.4 〜 20.4mm）

// 同軸 M4 ウエイト調整機構（+X 端・樹脂直タップでナットスロット省略）
m4_tap_d = 3.4;             // M4タッピング下穴径（PETG直タップ用）
m4_thread_len = 8.3;        // タップ有効長（X = 13.7 〜 22.0mm）
tip_corner_r = 3.0;         // +X 外端（取り付け時外側）のY軸方向エッジR

// === 外形・導出寸法 ===
body_w = 15.5;              // Y方向幅（±7.75mm、上面アール無しによりポケット両側1.25mm壁を確保）
rod_center_z = sleeve_od / 2 - front_flat_cut; // 4.7mm
rod_teardrop_top_z = rod_center_z + (sleeve_id / 2) * 1.15; // ~8.265mm

magnet_btm_z = rod_teardrop_top_z + 0.6; // ~8.865mm
magnet_top_z = magnet_btm_z + magnet_fit_h; // ~12.065mm
body_h = magnet_top_z + magnet_top_wall;    // ~12.865mm

total_length = insert_depth + m4_thread_len; // 22.0mm
m3_top_z = rod_center_z + m3_boss_top_offset; // 10.9mm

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

module cw_body(l, w, h, r_tip = 3.0) {
    // X=0 側はフラット端面、X=l 側（外側）のみ Z方向（組付け時Y軸方向）に r_tip のアールを付けたボディ
    // 印刷時上面（設置時後ろ側の面）にはアールを付けず、幅増加を抑える
    hull() {
        translate([0, -w / 2, 0])
            cube([l - r_tip, w, h]);
        for (sy = [-1, 1]) {
            translate([l - r_tip, sy * (w / 2 - r_tip), 0])
                cylinder(r = r_tip, h = h);
        }
    }
}

module cw_xz() {
    difference() {
        // 1. 本体ボディ（+X 外端のみ Y軸方向エッジ R3、上面アール無し）
        cw_body(total_length, body_w, body_h, r_tip = tip_corner_r);

        // A. アルミパイプ差し込み穴（X = -0.5 〜 13.7mm、上端カットティアドロップ）
        translate([insert_depth / 2 - 0.25, 0, rod_center_z])
            rotate([90, 0, 90])
            teardrop_bore(sleeve_id, insert_depth + 0.5);

        // B. M3 ネジ座面のC字ざぐりスロット（X = -0.5 〜 m3_x の長方形＋半円を m3_top_z まで開放）
        union() {
            translate([m3_x, 0, m3_top_z])
                cylinder(d = m3_boss_d, h = body_h - m3_top_z + 1.0);
            translate([-0.5, -m3_boss_d / 2, m3_top_z])
                cube([m3_x + 0.5, m3_boss_d, body_h - m3_top_z + 1.0]);
        }

        // C. Z+ 側 M3 タッピング下穴（ロッド穴天井に 1層=0.2mm の捨て層ブリッジを残す）
        translate([m3_x, 0, rod_teardrop_top_z + layer_h])
            cylinder(d = m3_tap_d, h = m3_top_z - rod_teardrop_top_z + 0.5);

        // D. ネオジム磁石埋め込みポケット（Z = 8.865 〜 12.065mm、内部密閉）
        translate([magnet_x, 0, magnet_btm_z])
            cylinder(d = magnet_fit_d, h = magnet_fit_h);

        // E. 同軸 M4 タッピング下穴（X = 13.7 〜 22.0mm、上端カットティアドロップ）
        translate([insert_depth + m4_thread_len / 2, 0, rod_center_z])
            rotate([90, 0, 90])
            teardrop_bore(m4_tap_d, m4_thread_len + 1.0);
    }
}

cw_xz();

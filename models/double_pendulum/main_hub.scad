// 第一ロッド主軸ハブ（T字ジョイント）
// Main Axis Hub for First Rod (T-Joint)
//
// 印刷姿勢（デフォルト）:
//   Z=0 側（底面）: ハブ前面（+Y側）をフラットにしてビルドプレートへ接地
//   X軸方向        : 第一ロッド（OD 6.0mm アルミパイプ）貫通方向（上端カットティアドロップ）
//   Z+ 側（上向き）: M4ボルト抜け止め壁＋ベアリング内輪当てボス（-Y方向へ突出）
//
// 組み立て手順:
//   1. 印刷後、M4穴（六角穴の奥）および M3穴（ロッド穴の天井）にある 0.2mm 捨て層（1層膜）を
//      M4ボルトやピンバイス・ドライバー等で突き破って貫通させる
//   2. パイプを通す前に、Z=0側（前面）の六角穴から M4 六角ボルトを差し込む
//      （ボルト頭は奥の六角穴で回り止めされ、ネジ軸が Z+ 側へ突き出る）
//   3. 第一ロッド（片側のみ M3 バカ穴加工）を X軸穴へ通し、Z+ 側の局部ボスにある M3 タッピング穴から
//      M3×8mm ネジでパイプ内壁を前面（Z=0 側）の外殻内壁へ押し付けて固定する
//   4. 共通軸受けパーツ → M4ワッシャー＋予圧ナット → CW_Y1ウエイト＋固定ナットを締結

$fn = 72;

// === 調達部材・クリアランス設定 ===
layer_h = 0.2;              // スライス積層ピッチ（捨て層 1層分）
pipe_od = 6.0;              // アルミパイプ外径
sleeve_id = 6.2;            // パイプ貫通穴径（+0.2mm）
sleeve_od = 10.4;           // ロッド外殻外径（肉厚 2.1mm にスリム化）
hub_center_od = 13.0;       // 中央 M4 ポケット部の外径（六角穴の肉厚確保）
hub_length = 30.0;          // X方向全長（±13.0mm）
front_flat_cut = 0.5;       // ビルドプレート接地用の底面フラットカット量

// M3 ロッド固定ネジ（X = +8.5mm 位置、Z+ 側の局部肉厚ボスのみタッピング下穴貫通・前面 Z=0 側は完全無穴）
m3_x = 10.5;                 // 中心からのオフセット位置
m3_tap_d = 2.5;             // M3タッピング下穴径（Z+ 側のみ）
m3_boss_d = 7.8;            // Z+ 側 M3 ネジ部の局部肉厚ボス径
m3_boss_top_offset = 6.2;   // パイプ中心からのZ+突出量（捨て層 0.2mm を除き約2.4mmのタップ代確保）

// M4 主軸スタッドボルト部（六角ボルト専用に高さを詰めて Y オフセットを最小化）
m4_clear_d = 4.2;           // M4ボルト貫通穴径
m4_hex_af = 7.3;            // M4六角ボルト頭・対辺幅（7.0mm +0.3mm）
m4_pocket_h = 3.0;          // 六角ボルト頭（2.8mm）＋余裕 0.2mm
pipe_pocket_wall = 0.6;     // パイプティアドロップ頂点〜ボルト頭底面間の余裕（パイプ本体から約1.2mm離隔）
retaining_wall = 2.0;       // ボルト頭抜け止め壁厚
boss_od = 6.5;              // ベアリング内輪当てボス外径（外輪と非接触）
boss_h = 2.0;               // ベアリング内輪当てボス突出量

// === 導出寸法 ===
pipe_center_z = sleeve_od / 2 - front_flat_cut; // 4.7mm
pipe_teardrop_top_z = pipe_center_z + (sleeve_id / 2) * 1.15; // ~8.265mm
pocket_btm_z = pipe_teardrop_top_z + pipe_pocket_wall; // ~8.865mm
pocket_top_z = pocket_btm_z + m4_pocket_h;             // ~11.865mm
boss_base_z = pocket_top_z + retaining_wall;           // ~13.865mm
total_height = boss_base_z + boss_h;                   // ~15.865mm

module teardrop_bore(d, h, cap_ratio = 1.15) {
    // 横向き円筒穴の頂点垂れ防止用・上端カットオフ付きティアドロップ断面（45度オーバーハング）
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

module main_hub() {
    difference() {
        // 外形全体を Z >= 0 でフラットクリップ
        intersection() {
            union() {
                // 1. 第一ロッド貫通スリーブ本体（X軸方向・スリム化）
                translate([0, 0, pipe_center_z])
                    rotate([0, 90, 0])
                    cylinder(d = sleeve_od, h = hub_length, center = true);

                // 2. M4 ボルト頭ポケット外殻（中央部、Z軸方向へ立ち上げ）
                hull() {
                    translate([0, 0, pipe_center_z])
                        rotate([0, 90, 0])
                        cylinder(d = sleeve_od, h = hub_center_od, center = true);
                    cylinder(d = hub_center_od, h = boss_base_z);
                }

                // 3. M3 ネジ部の局部肉厚ボス（X = m3_x 付近の Z+ 側のみ厚くする）
                translate([m3_x, 0, pipe_center_z])
                    cylinder(d = m3_boss_d, h = m3_boss_top_offset);

                // 4. ベアリング内輪当てスペーサーボス（Z+ 方向へ突出）
                translate([0, 0, boss_base_z - 0.5])
                    cylinder(d = boss_od, h = boss_h + 0.5);
            }

            // 底面 Z >= 0 にクリップ
            translate([0, 0, 50])
                cube([100, 100, 100], center = true);
        }

        // A. 第一ロッド貫通穴（X軸方向・上端カットティアドロップ）
        translate([0, 0, pipe_center_z])
            rotate([90, 0, 90])
            teardrop_bore(sleeve_id, hub_length + 1.0);

        // B. M4 ボルト挿入用・六角穴（Z=0 前面から pocket_top_z まで貫通・30度回転）
        let(hex_r = m4_hex_af / (2 * cos(30)))
        translate([0, 0, -1.0])
            rotate([0, 0, 30])
            cylinder(r = hex_r, h = pocket_top_z + 1.0, $fn = 6);

        // C. M4 ボルト軸貫通穴（ポケット天井に 1層=0.2mm の捨て層ブリッジを残す）
        translate([0, 0, pocket_top_z + layer_h])
            cylinder(d = m4_clear_d, h = retaining_wall + boss_h + 0.5);

        // D. Z+ 側のみの M3 タッピング下穴（ロッド穴天井に 1層=0.2mm の捨て層ブリッジを残す）
        translate([m3_x, 0, pipe_teardrop_top_z + layer_h])
            cylinder(d = m3_tap_d, h = m3_boss_top_offset);
    }
}

main_hub();

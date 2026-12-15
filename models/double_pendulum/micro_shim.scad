// 複列ベアリング内輪用マイクロシム（4種×2個・ランナー連結版）
// Micro Shims for 694ZZ Inner Ring (0.6 / 0.8 / 1.0 / 1.2 mm x 2 pcs, Runner-connected)
//
// 694ZZ（ID 4.0mm / OD 10.0mm）の内輪のみに接触し、シールドやハウジング中央ひだに
// 干渉しない外径 6.0mm / 内径 4.2mm の剛体スペーサーリング。
// 糸引き・ベッド剥がれ防止のため、中央ランナーで全8個を連結しています。
// 印刷後、ニッパー等でゲートを切り離し、最も回転が軽くなる厚みを1枚選んで挟んでください。

$fn = 64;

shim_od = 6.0;          // 694ZZ 内輪外径に合わせる
shim_id = 4.2;          // M4 ボルト貫通径（+0.2mm）
thicknesses = [0.6, 0.8, 1.0, 1.2];

col_spacing = 12.0;     // X方向の列間隔
shim_y_offset = 8.0;    // ランナー中心からのYオフセット（±8.0mm）

runner_w = 6.5;         // ランナー幅
runner_h = 0.6;         // ランナー厚み
gate_w = 1.2;           // ゲート幅（切り離しやすい細幅）
gate_h = 0.4;           // ゲート厚み（2層分）

module micro_shim(h) {
    difference() {
        cylinder(d = shim_od, h = h);
        translate([0, 0, -0.1])
            cylinder(d = shim_id, h = h + 0.2);
    }
}

module shim_tree() {
    n = len(thicknesses);
    total_span = (n - 1) * col_spacing;
    runner_len = total_span + 10.0;

    // 1. 中央ランナー本体
    translate([-runner_len / 2, -runner_w / 2, 0])
        cube([runner_len, runner_w, runner_h]);

    // 2. 各厚みのシム（上下2個）＋ゲート＋厚み刻印
    for (i = [0 : n - 1]) {
        x = (i - (n - 1) / 2) * col_spacing;
        t = thicknesses[i];
        label = str(t);

        // +Y 側シム
        translate([x, shim_y_offset, 0])
            micro_shim(t);

        // -Y 側シム
        translate([x, -shim_y_offset, 0])
            micro_shim(t);

        // ランナー〜上下シムを繋ぐゲート（シム外周に 0.3mm 食い込ませて確実に連結）
        let(gate_len = (shim_y_offset - shim_od / 2 + 0.3) * 2 + runner_w)
        translate([x - gate_w / 2, -(shim_y_offset - shim_od / 2 + 0.3), 0])
            cube([gate_w, (shim_y_offset - shim_od / 2 + 0.3) * 2, gate_h]);

        // ランナー上面の厚みラベル
        translate([x, 0, runner_h - 0.05])
            linear_extrude(height = 0.45)
            text(label, size = 3.6, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

shim_tree();

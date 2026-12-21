namespace visual_scale;
import std;
import math;
struct Axis { low: f64 = 0.0, high: f64 = 0.0, extent: i64 = 0, logarithmic: bool = false, }
inline fn scale_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid viewport", "no data", "invalid domain", "missing value", "outside domain"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
inline fn domain(values: const f64[:], logarithmic: bool, extent: i64, out: Axis&) -> i64 {
    if extent < 1 || extent > 1000000 { return 1; }
    var lo = 1.0 / 0.0; var hi = -1.0 / 0.0;
    for v in values {
        if v - v == 0.0 {
            lo = if v < lo { v } else { lo };
            hi = if v > hi { v } else { hi };
        }
    }
    if lo > hi { return 2; }
    if (logarithmic && lo <= 0.0) || (hi - lo) - (hi - lo) != 0.0 || (logarithmic && hi > lo && log(hi) == log(lo)) { return 3; }
    out = Axis { low: lo, high: hi, extent: extent, logarithmic: logarithmic }; return 0;
}
inline fn map_value(a: Axis, v: f64, pixel: f64&) -> i64 {
    if a.extent < 1 || a.extent > 1000000 { return 1; }
    if !is_finite(v) { return 4; }
    if !is_finite(a.low) || !is_finite(a.high) || a.high < a.low || !is_finite(a.high - a.low) || (a.logarithmic && a.low <= 0.0) { return 3; }
    if v < a.low || v > a.high { return 5; }
    var ratio = 0.5;
    if a.low < a.high {
        if a.logarithmic { let span = log(a.high) - log(a.low); if span <= 0.0 { return 3; } ratio = (log(v) - log(a.low)) / span; }
        else { ratio = (v - a.low) / (a.high - a.low); }
    }
    if !is_finite(ratio) || ratio < 0.0 || ratio > 1.0 { return 3; }
    pixel = ratio * a.extent; return 0;
}
inline fn ticks(a: Axis, steps: i64, out: f64[:]) -> i64 {
    if a.extent < 1 || a.extent > 1000000 || !is_finite(a.low) || !is_finite(a.high) || a.high < a.low || !is_finite(a.high - a.low) || (a.logarithmic && a.low <= 0.0) || steps < 1 || steps > 100 || out.len <= steps { return 0; }
    out[0] = a.low; if a.low == a.high { return 1; }
    let lo_l = if a.logarithmic { log(a.low) } else { a.low };
    let span = if a.logarithmic { log(a.high) - lo_l } else { a.high - a.low };
    if a.logarithmic && span <= 0.0 { return 0; }
    for i in steps - 1 {
        let t = ((i + 1) as f64) / steps;
        out[i + 1] = if a.logarithmic { exp(lo_l + t * span) } else { lo_l + t * span };
    }
    out[steps] = a.high; return steps + 1;
}
inline fn nearest(a: Axis, values: const f64[:], x: f64) -> i64 {
    if !is_finite(x) || x < 0.0 || x > a.extent || a.extent < 1 || a.extent > 1000000 || !is_finite(a.low) || !is_finite(a.high) || a.high < a.low || !is_finite(a.high - a.low) || (a.logarithmic && a.low <= 0.0) { return -1; }
    let same = a.low == a.high;
    let lo_l = if !same && a.logarithmic { log(a.low) } else { a.low };
    let span = if !same && a.logarithmic { log(a.high) - lo_l } else { a.high - a.low };
    if !same && a.logarithmic && span <= 0.0 { return -1; }
    let t = x / (a.extent as f64);
    let target = if same { a.low } else if a.logarithmic { exp(lo_l + t * span) } else { lo_l + t * span };
    var lo_i: i64 = -1; var lo_v = -1.0 / 0.0;
    var hi_i: i64 = -1; var hi_v = 1.0 / 0.0;
    let alo = a.low; let ahi = a.high;
    for v, i in values {
        let vl = if v >= alo && v <= target { v } else { -1.0 / 0.0 };
        let vh = if v <= ahi && v >= target { v } else { 1.0 / 0.0 };
        if vl > lo_v { lo_v = vl; lo_i = i; }
        if vh < hi_v { hi_v = vh; hi_i = i; }
    }
    let first = if lo_i >= 0 && (hi_i < 0 || lo_i <= hi_i) { lo_i } else { hi_i };
    let second = if first == lo_i { hi_i } else { lo_i };
    var index: i64 = -1; var best = 1000001.0;
    if first >= 0 { let v = values[first]; let r = if same { 0.5 } else { ((if a.logarithmic { log(v) } else { v }) - lo_l) / span }; let p = r * a.extent; let d = if p < x { x - p } else { p - x }; if d < best { best = d; index = first; } }
    if second >= 0 && second != first { let v = values[second]; let r = if same { 0.5 } else { ((if a.logarithmic { log(v) } else { v }) - lo_l) / span }; let p = r * a.extent; let d = if p < x { x - p } else { p - x }; if d < best { best = d; index = second; } }
    return index;
}
inline fn legend(a: Axis, label: const u8[:], out: u8[>..]&) {
    out.append(label); out.append(if a.logarithmic { " (log)" } else { " (linear)" });
}

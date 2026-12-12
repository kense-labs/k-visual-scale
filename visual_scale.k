namespace visual_scale;
import std;
import math;
struct Axis { low: f64 = 0.0, high: f64 = 0.0, extent: i64 = 0, logarithmic: bool = false, }
fn scale_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid viewport", "no data", "invalid domain", "missing value", "outside domain"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
fn domain(values: const f64[:], logarithmic: bool, extent: i64, out: Axis&) -> i64 {
    if extent < 1 || extent > 1000000 { return 1; }
    var a = Axis { extent: extent, logarithmic: logarithmic, .. }; var found = false;
    for v in values {
        if !is_finite(v) { continue; }
        if logarithmic && v <= 0.0 { return 3; }
        if !found { a.low = v; a.high = v; found = true; }
        if v < a.low { a.low = v; } if v > a.high { a.high = v; }
    }
    if !found { return 2; }
    if !is_finite(a.high - a.low) || (logarithmic && a.high > a.low && log(a.high) == log(a.low)) { return 3; }
    out = a; return 0;
}
fn map_value(a: Axis, v: f64, pixel: f64&) -> i64 {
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
fn ticks(a: Axis, steps: i64, out: f64[:]) -> i64 {
    var check = 0.0; if map_value(a, a.low, check) != 0 || steps < 1 || steps > 100 || out.len <= steps { return 0; }
    out[0] = a.low; if a.low == a.high { return 1; }
    for i in steps - 1 {
        let t = ((i + 1) as f64) / steps;
        out[i + 1] = if a.logarithmic { exp(log(a.low) + t * (log(a.high) - log(a.low))) } else { a.low + t * (a.high - a.low) };
    }
    out[steps] = a.high; return steps + 1;
}
fn nearest(a: Axis, values: const f64[:], x: f64) -> i64 {
    if !is_finite(x) || x < 0.0 || x > a.extent { return -1; }
    var index = -1; var best = 1000001.0;
    for v, i in values { var p = 0.0; if map_value(a, v, p) != 0 { continue; } let dist = if p < x { x - p } else { p - x }; if dist < best { best = dist; index = i; } }
    return index;
}
fn legend(a: Axis, label: const u8[:], out: u8[>..]&) {
    out.append(label); out.append(if a.logarithmic { " (log)" } else { " (linear)" });
}

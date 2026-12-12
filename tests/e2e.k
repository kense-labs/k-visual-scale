import std;
import visual_scale from "..";
import math;
fn main() {
    var a = visual_scale::Axis { .. }; var b = visual_scale::Axis { .. }; var x = 99.0;
    let missing = sqrt(-1.0); let values = [-5.0, missing, 0.0, 5.0]; let logdata = [1.0, 10.0, 100.0];
    assert(visual_scale::domain(values[..], false, 300, a) == 0 && visual_scale::domain(logdata[..], true, 200, b) == 0);
    assert(visual_scale::scale_diagnostic(visual_scale::map_value(a, missing, x)) == "missing value" && x == 99.0);
    assert(visual_scale::map_value(a, 0.0, x) == 0 && x == 150.0 && visual_scale::nearest(a, values[..], 149.0) == 2);
    assert(visual_scale::domain(values[..], true, 100, b) == 3 && b.extent == 200);
    assert(visual_scale::map_value(b, 10.0, x) == 0 && x > 99.999 && x < 100.001);
    var t: f64[3] = [0.0; 3]; assert(visual_scale::ticks(b, 2, t[..]) == 3 && t[0] == 1.0 && t[1] > 9.999 && t[1] < 10.001 && t[2] == 100.0);
    var key = str(""); visual_scale::legend(b, "cost", key); assert(key[..] == "cost (log)");
    assert(visual_scale::domain(values[0..0], false, 30, a) == 2 && a.extent == 300);
    assert(visual_scale::domain(values[0..1], false, 30, a) == 0 && visual_scale::map_value(a, -5.0, x) == 0 && x == 15.0);
    assert(visual_scale::ticks(a, 2, t[..]) == 1 && t[0] == -5.0);
    print("E2E OK");
}

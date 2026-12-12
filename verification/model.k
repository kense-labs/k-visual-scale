import std;
import visual_scale from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for lo in 5 { for span in 5 { for pos in 10 {
        let start = lo - 2; let value = pos - 3;
        let vals = [start as f64, start + span];
        var a = visual_scale::Axis { .. }; assert(visual_scale::domain(vals[..], false, 120, a) == 0);
        var x = 999.0; let rc = visual_scale::map_value(a, value, x);
        let want = value >= start && value <= start + span;
        let expect = if !want { 999 } else { if span == 0 { 60 } else { (value - start) * (120 / span) } };
        law(k, want, rc == 0, x == expect); k += 1;
    } } }
}

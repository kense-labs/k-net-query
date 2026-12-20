import std;
import net_query from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let qs = ["", "a=1", "?a=1&b=2", "a=1&b=2&c=3", "a=%2", "=1"];
    let cnts = [0, 1, 2, 3, -1, -1];
    for qi in 6 {
        for mp in 1..5 {
            var out = str("keep");
            let r = net_query::parse_pairs(qs[qi], mp, out);
            let exp = cnts[qi] >= 0 && cnts[qi] <= mp;
            let post = if exp {
                r.rc == 0 && r.pair_count == cnts[qi]
            } else {
                r.rc != 0 && out[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}

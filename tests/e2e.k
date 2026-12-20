import std;
import net_query from "..";

fn main() {
    // 01: decode ?k=v+x&k=2%21&flag
    var out: u8[>..] = [];
    let r = net_query::parse_pairs("?a=hello+world&a=2%21&flag", 8, out);
    assert(r.ok && r.pair_count == 3 && out[..] == "a=hello world\na=2!\nflag=\n");

    // 02: diagnostics for too many pairs, bad % escape, empty key
    var keep = str("old");
    let e1 = net_query::parse_pairs("a=1&b=2&c=3", 2, keep);
    assert(!e1.ok && e1.rc == 2 && net_query::query_diagnostic(e1.rc) == "too_many_query_pairs" && keep[..] == "old");
    let e2 = net_query::parse_pairs("a=%ZZ", 4, keep);
    assert(!e2.ok && e2.rc == 3 && net_query::query_diagnostic(e2.rc) == "invalid_percent_encoding");
    let e3 = net_query::parse_pairs("=val", 4, keep);
    assert(!e3.ok && e3.rc == 4 && net_query::query_diagnostic(e3.rc) == "empty_key_in_pair");

    // 03: empty query & replay
    let r0 = net_query::parse_pairs("?", 4, out);
    assert(r0.ok && r0.pair_count == 0 && out.len == 0);
    print("E2E OK");
}

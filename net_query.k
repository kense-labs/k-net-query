namespace net_query;
import std;
import .internal.net_query_core;

struct QueryResult {
    ok:            bool = false,
    rc:            i64  = 0,
    pair_count:    i64  = 0,
    decoded_bytes: i64  = 0,
}

inline fn query_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_max_pairs"; }
    if rc == 2 { return "too_many_query_pairs"; }
    if rc == 3 { return "invalid_percent_encoding"; }
    if rc == 4 { return "empty_key_in_pair"; }
    return "unknown_query_error";
}

// Parse query into canonical "key=value\n" decoded lines inside out.
fn parse_pairs(raw: const u8[:], max_pairs: i64, out: u8[>..]&) -> QueryResult {
    if max_pairs < 1 || max_pairs > 64 {
        return QueryResult { ok: false, rc: 1, .. };
    }
    var s = raw;
    if s.len > 0 && s[0] == 63 { s = s[1..]; } // strip leading '?'
    if s.len == 0 {
        out.clear();
        return QueryResult { ok: true, rc: 0, pair_count: 0, decoded_bytes: 0 };
    }
    var buf:   u8[>..] = [];
    var count: i64     = 0;
    var start: i64     = 0;
    for i in 0..s.len + 1 {
        if i == s.len || s[i] == 38 { // '&'
            let seg = net_query_core::_k_sub(s[..], start, i);
            if seg.len > 0 {
                if count >= max_pairs {
                    return QueryResult { ok: false, rc: 2, .. };
                }
                var eq: i64 = -1;
                for j in seg.len {
                    if seg[j] == 61 { eq = j; break; }
                }
                let k_raw = if eq >= 0 { seg[..eq] } else { seg };
                let v_raw = if eq >= 0 { seg[eq + 1..] } else { "" };
                if k_raw.len == 0 {
                    return QueryResult { ok: false, rc: 4, .. };
                }
                if !net_query_core::decode_part(k_raw, buf) {
                    return QueryResult { ok: false, rc: 3, .. };
                }
                buf.push(61);
                if !net_query_core::decode_part(v_raw, buf) {
                    return QueryResult { ok: false, rc: 3, .. };
                }
                buf.push(10);
                count += 1;
            }
            start = i + 1;
        }
    }
    out.clear();
    out.append(buf[..]);
    return QueryResult { ok: true, rc: 0, pair_count: count, decoded_bytes: out.len };
}

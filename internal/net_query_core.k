namespace net_query_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn hex_val(b: u8) -> i64 {
    if b >= 48 && b <= 57 { return (b - 48) as i64; }
    if b >= 65 && b <= 70 { return (b - 55) as i64; }
    if b >= 97 && b <= 102 { return (b - 87) as i64; }
    return -1;
}

inline fn decode_part(s: const u8[:], out: u8[>..]&) -> bool {
    var i: i64 = 0;
    while i < s.len {
        let c = s[i];
        if c == 43 { // '+'
            out.push(32);
            i += 1;
        } else if c == 37 { // '%'
            if i + 2 >= s.len { return false; }
            let hi = hex_val(s[i + 1]);
            let lo = hex_val(s[i + 2]);
            if hi < 0 || lo < 0 { return false; }
            out.push((hi * 16 + lo) as u8);
            i += 3;
        } else {
            out.push(c);
            i += 1;
        }
    }
    return true;
}

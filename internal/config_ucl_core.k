namespace config_ucl_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn trim_ws(s: const u8[:]) -> const u8[:] {
    var a: i64 = 0;
    var b = s.len;
    while a < b && (s[a] == 32 || s[a] == 9 || s[a] == 13 || s[a] == 10) {
        a += 1;
    }
    while b > a && b > 0 && b <= s.len && (s[b - 1] == 32 || s[b - 1] == 9 || s[b - 1] == 13 || s[b - 1] == 10 || s[b - 1] == 59) {
        b -= 1;
    }
    return _k_sub(s[..], a, b);
}

inline fn unit_multiplier(u: u8) -> i64 {
    if u == 107 || u == 75 {
        return 1024;
    }
    if u == 109 || u == 77 {
        return 1048576;
    }
    if u == 103 || u == 71 {
        return 1073741824;
    }
    if u == 115 || u == 83 {
        return 1;
    }
    if u == 104 || u == 72 {
        return 3600;
    }
    return 0;
}

inline fn parse_uint_prefix(s: const u8[:]) -> i64, i64 {
    var i:   i64 = 0;
    var acc: i64 = 0;
    while i < s.len && s[i] >= 48 && s[i] <= 57 {
        acc = acc * 10 + (s[i] as i64 - 48);
        i += 1;
    }
    return acc, i;
}

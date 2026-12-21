namespace config_ucl;

import std;
import .internal.config_ucl_core;

struct UclField {
    key: u8[..47] = "",
    num: i64      = 0,
}

struct UclObject {
    fields: UclField[32] = [UclField { .. }; 32],
    count:  i64          = 0,
}

inline fn ucl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "syntax_error";
    }
    if rc == 2 {
        return "invalid_unit";
    }
    if rc == 3 {
        return "duplicate_key";
    }
    return "capacity_exceeded";
}

inline fn lookup_num(obj: UclObject&, key: const u8[:]) -> i64, bool {
    for i in obj.count {
        if obj.fields[(i) & 31].key[..] == key {
            return obj.fields[(i) & 31].num, true;
        }
    }
    return 0, false;
}

inline fn has_key(obj: UclObject&, key: const u8[:]) -> bool {
    for i in obj.count {
        if obj.fields[(i) & 31].key[..] == key {
            return true;
        }
    }
    return false;
}

inline fn lookup_num_or(obj: UclObject&, key: const u8[:], fallback: i64) -> i64 {
    for i in obj.count {
        if obj.fields[(i) & 31].key[..] == key {
            return obj.fields[(i) & 31].num;
        }
    }
    return fallback;
}

fn set_num(obj: UclObject&, key: const u8[:], num: i64) -> i64 {
    if key.len == 0 || key.len > 47 {
        return 1;
    }
    for i in obj.count {
        if obj.fields[(i) & 31].key[..] == key {
            obj.fields[(i) & 31].num = num;
            return 0;
        }
    }
    if obj.count >= 32 {
        return 4;
    }
    obj.fields[(obj.count) & 31] = UclField { key: key, num: num };
    obj.count += 1;
    return 0;
}

fn read_object(obj: UclObject&, src: const u8[:]) -> i64 {
    var next = UclObject { .. };
    var body = config_ucl_core::trim_ws(src);
    if body.len >= 2 && body[0] == 123 && body[body.len - 1] == 125 {
        body = config_ucl_core::trim_ws(body[1..body.len - 1]);
    }
    if body.len == 0 {
        obj.count = 0;
        return 0;
    }
    for raw in split(body, '\n') {
        let line = config_ucl_core::trim_ws(raw);
        if line.len == 0 || line[0] == 35 {
            continue;
        }
        var sep: i64 = -1;
        for i in line.len {
            if line[i] == 61 || line[i] == 58 {
                sep = i;
                break;
            }
        }
        if sep <= 0 {
            return 1;
        }
        let k = config_ucl_core::trim_ws(line[..sep]);
        let v = config_ucl_core::trim_ws(line[sep + 1..]);
        if k.len == 0 || k.len > 47 || v.len == 0 {
            return 1;
        }
        let _, exists = lookup_num(next, k);
        if exists {
            return 3;
        }
        let base, consumed = config_ucl_core::parse_uint_prefix(v);
        if consumed == 0 {
            return 1;
        }
        var final_val = base;
        if consumed < v.len {
            if consumed + 1 != v.len {
                return 2;
            }
            let mult = config_ucl_core::unit_multiplier(v[consumed]);
            if mult <= 0 {
                return 2;
            }
            final_val = base * mult;
        }
        if next.count >= 32 {
            return 4;
        }
        next.fields[(next.count) & 31] = UclField { key: k, num: final_val };
        next.count += 1;
    }
    for i in next.count {
        obj.fields[(i) & 31] = next.fields[(i) & 31];
    }
    obj.count = next.count;
    return 0;
}

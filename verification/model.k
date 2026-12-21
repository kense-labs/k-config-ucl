import std;
import config_ucl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for unit_kind in 6 {
        for sep_kind in 2 {
            for dup in 2 {
                var s = str("mem");
                s.append(if sep_kind == 0 { " = 2" } else { ": 2" });
                var mult: i64 = 1;
                var valid_unit = true;
                if unit_kind == 0 {
                    mult = 1;
                } else if unit_kind == 1 {
                    s.append("k");
                    mult = 1024;
                } else if unit_kind == 2 {
                    s.append("m");
                    mult = 1048576;
                } else if unit_kind == 3 {
                    s.append("h");
                    mult = 3600;
                } else if unit_kind == 4 {
                    s.append("z");
                    valid_unit = false;
                } else {
                    s.append("kb");
                    valid_unit = false;
                }
                if dup == 1 {
                    s.append("\nmem = 1");
                }
                let expected = valid_unit && dup == 0;
                var obj = config_ucl::UclObject { .. };
                let rc = config_ucl::read_object(obj, s[..]);
                let actual = rc == 0;
                let v, found = config_ucl::lookup_num(obj, "mem");
                let post = if expected {
                    found && v == 2 * mult && config_ucl::has_key(obj, "mem") && config_ucl::lookup_num_or(obj, "none", -1) == -1
                } else {
                    !found && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var o = config_ucl::UclObject { .. };
    let rc_s = config_ucl::set_num(o, "k", 42);
    law(idx, true, rc_s == 0, config_ucl::lookup_num_or(o, "k", 0) == 42);
}

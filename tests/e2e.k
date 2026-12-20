import std;
import config_ucl from "..";

fn main() {
    var obj = config_ucl::UclObject { .. };
    let rc = config_ucl::read_object(obj, "{\n  cache = 4k;\n  timeout: 2h;\n  retries = 3\n}");
    assert(rc == 0 && obj.count == 3);
    let c, ok_c = config_ucl::lookup_num(obj, "cache");
    let t, ok_t = config_ucl::lookup_num(obj, "timeout");
    assert(ok_c && c == 4096 && ok_t && t == 7200);

    // Invalid unit rejected without modifying obj
    let rc_bad = config_ucl::read_object(obj, "cache = 4z");
    assert(rc_bad == 2 && config_ucl::ucl_diagnostic(rc_bad) == "invalid_unit");
    assert(obj.count == 3);

    // Duplicate key rejected
    var o2 = config_ucl::UclObject { .. };
    assert(config_ucl::read_object(o2, "a=1\na=2") == 3);
    print("E2E OK");
}

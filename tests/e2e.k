import std;
import config_ucl from "..";

fn main() {
    var obj = config_ucl::UclObject { .. };
    let rc = config_ucl::read_object(obj, "{\n  cache = 4k;\n  timeout: 2h;\n  retries = 3\n}");
    assert(rc == 0 && obj.count == 3);
    let c, ok_c = config_ucl::lookup_num(obj, "cache");
    let t, ok_t = config_ucl::lookup_num(obj, "timeout");
    assert(ok_c && c == 4096 && ok_t && t == 7200);
    assert(config_ucl::has_key(obj, "cache") && !config_ucl::has_key(obj, "missing"));
    assert(config_ucl::lookup_num_or(obj, "cache", 0) == 4096 && config_ucl::lookup_num_or(obj, "missing", 99) == 99);
    assert(config_ucl::set_num(obj, "retries", 5) == 0 && config_ucl::lookup_num_or(obj, "retries", 0) == 5);
    assert(config_ucl::set_num(obj, "extra", 7) == 0 && obj.count == 4);
    assert(config_ucl::set_num(obj, "", 1) == 1);

    // Invalid unit rejected without modifying obj
    let rc_bad = config_ucl::read_object(obj, "cache = 4z");
    assert(rc_bad == 2 && config_ucl::ucl_diagnostic(rc_bad) == "invalid_unit");
    assert(obj.count == 4);

    // Duplicate key rejected
    var o2 = config_ucl::UclObject { .. };
    assert(config_ucl::read_object(o2, "a=1\na=2") == 3);

    // Empty object, comments, m/g/s units, syntax errors, capacity, diagnostics
    assert(config_ucl::read_object(o2, "{}") == 0 && o2.count == 0);
    assert(config_ucl::read_object(o2, "# c\n\nm = 1m\ng = 2g\ns = 3s\n") == 0 && o2.count == 3);
    assert(config_ucl::read_object(o2, "nosep") == 1);
    assert(config_ucl::read_object(o2, "a = ") == 1);
    assert(config_ucl::read_object(o2, "a = xyz") == 1);
    assert(config_ucl::read_object(o2, "a = 4kb") == 2);
    assert(config_ucl::read_object(o2, "k0=1\nk1=1\nk2=1\nk3=1\nk4=1\nk5=1\nk6=1\nk7=1\nk8=1\nk9=1\nk10=1\nk11=1\nk12=1\nk13=1\nk14=1\nk15=1\nk16=1\nk17=1\nk18=1\nk19=1\nk20=1\nk21=1\nk22=1\nk23=1\nk24=1\nk25=1\nk26=1\nk27=1\nk28=1\nk29=1\nk30=1\nk31=1\nk32=1") == 4);
    assert(config_ucl::ucl_diagnostic(0) == "ok");
    assert(config_ucl::ucl_diagnostic(1) == "syntax_error");
    assert(config_ucl::ucl_diagnostic(3) == "duplicate_key");
    assert(config_ucl::ucl_diagnostic(4) == "capacity_exceeded");
    print("E2E OK");
}

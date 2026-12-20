import std;
import net_link from "..";

fn main() {
    // 01: active ethernet, no-carrier link, and loopback
    let s1 = net_link::link_status("eth0", true, true, 1500, 1000);
    assert(s1.ok && s1.oper_state == 2 && s1.routable && !s1.loopback);
    let s2 = net_link::link_status("eth0", true, false, 1500, 1000);
    assert(s2.ok && s2.oper_state == 1 && !s2.routable);
    let s3 = net_link::link_status("lo0", true, false, 16384, 0);
    assert(s3.ok && s3.oper_state == 2 && s3.loopback && s3.routable);

    // 02: diagnostics for bad name, bad MTU, negative speed
    let e1 = net_link::link_status("", true, true, 1500, 1000);
    assert(!e1.ok && e1.rc == 1 && net_link::link_diagnostic(e1.rc) == "invalid_interface_name");
    let e2 = net_link::link_status("eth0", true, true, 67, 1000);
    assert(!e2.ok && e2.rc == 2 && net_link::link_diagnostic(e2.rc) == "invalid_mtu_range");
    let e3 = net_link::link_status("eth0", true, true, 1500, -10);
    assert(!e3.ok && e3.rc == 3 && net_link::link_diagnostic(e3.rc) == "invalid_link_speed");

    // 03: minimal valid IPv4 MTU=68 replay
    let s4 = net_link::link_status("wg0", true, true, 68, 100);
    assert(s4.ok && s4.mtu == 68 && s4.routable);
    // diagnostic coverage
    assert(net_link::link_diagnostic(0) == "ok");
    assert(net_link::link_diagnostic(1) == "invalid_interface_name");
    assert(net_link::link_diagnostic(2) == "invalid_mtu_range");
    assert(net_link::link_diagnostic(3) == "invalid_link_speed");
    assert(net_link::link_diagnostic(99) == "unknown_link_error");
    assert(net_link::link_diagnostic(-1) == "unknown_link_error");
    print("E2E OK");
}

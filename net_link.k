namespace net_link;
import std;
import .internal.net_link_core;

struct LinkState {
    ok:         bool = false,
    rc:         i64  = 0,
    oper_state: i64  = 0,
    routable:   bool = false,
    loopback:   bool = false,
    mtu:        i64  = 0,
    speed_mbps: i64  = 0,
}

inline fn link_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_interface_name"; }
    if rc == 2 { return "invalid_mtu_range"; }
    if rc == 3 { return "invalid_link_speed"; }
    return "unknown_link_error";
}

inline fn link_status(
    if_name:    const u8[:],
    admin_up:   bool,
    carrier:    bool,
    mtu:        i64,
    speed_mbps: i64,
) -> LinkState {
    if !net_link_core::valid_ifname(if_name) {
        return LinkState { ok: false, rc: 1, .. };
    }
    if mtu < 68 || mtu > 65535 {
        return LinkState { ok: false, rc: 2, .. };
    }
    if speed_mbps < 0 || speed_mbps > 400000 {
        return LinkState { ok: false, rc: 3, .. };
    }
    let lb = net_link_core::is_loopback_name(if_name);
    let oper = net_link_core::compute_oper(admin_up, carrier, lb);
    let routable = oper == 2 && (lb || speed_mbps > 0);
    return LinkState {
        ok:         true,
        rc:         0,
        oper_state: oper,
        routable:   routable,
        loopback:   lb,
        mtu:        mtu,
        speed_mbps: speed_mbps,
    };
}

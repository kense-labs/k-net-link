namespace net_link_core;
import std;

inline fn valid_ifname(name: const u8[:]) -> bool {
    if name.len == 0 || name.len > 15 { return false; }
    for i in name.len {
        let c = name[i];
        let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 45 || c == 95 || c == 46;
        if !ok { return false; }
    }
    return true;
}

inline fn is_loopback_name(name: const u8[:]) -> bool {
    return name == "lo" || name == "lo0";
}

// Operstate codes: 0=DOWN, 1=LOWERLAYERDOWN (admin up, no carrier), 2=UP
inline fn compute_oper(admin_up: bool, carrier: bool, loopback: bool) -> i64 {
    if !admin_up { return 0; }
    if loopback || carrier { return 2; }
    return 1;
}

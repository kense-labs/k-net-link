import std;
import net_link from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let names = ["eth0", "lo0", "", "bad name"];
    let mtus = [67, 68, 1500, 65536];
    let speeds = [-1, 0, 1000];
    for ni in 4 {
        for mi in 4 {
            for si in 3 {
                let admin = (idx % 2) == 0;
                let carrier = (idx % 3) != 0;
                let r = net_link::link_status(names[ni], admin, carrier, mtus[mi], speeds[si]);
                let exp = ni < 2 && mtus[mi] >= 68 && mtus[mi] <= 65535 && speeds[si] >= 0;
                let post = if exp {
                    r.rc == 0 && r.mtu == mtus[mi] && (r.oper_state == 0 || admin)
                } else {
                    r.rc != 0 && !r.routable
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

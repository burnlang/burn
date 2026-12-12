// The classic n-body simulation: five bodies, every pair interacting each
// step, all in f64 with one sqrt and one divide per pair. Prints the energy
// before and after, scaled to integers so every language prints the same
// text. Written for the Burn benchmark set.

import math;

let STEPS = 5000000;                     // BENCH_N

struct Body { x: f64, y: f64, z: f64, vx: f64, vy: f64, vz: f64, mass: f64 }

fn energy(bs: Body[>..]&) -> f64 {
    var e = 0.0;
    let n = bs.len;
    for i in n {
        let b = bs[i];
        e += 0.5 * b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz);
        for j in i + 1..n {
            let c = bs[j];
            let dx = b.x - c.x;
            let dy = b.y - c.y;
            let dz = b.z - c.z;
            e -= b.mass * c.mass / sqrt(dx * dx + dy * dy + dz * dz);
        }
    }
    e
}

fn advance(bs: Body[>..]&, dt: f64) {
    let n = bs.len;
    for i in n {
        for j in i + 1..n {
            let dx = bs[i].x - bs[j].x;
            let dy = bs[i].y - bs[j].y;
            let dz = bs[i].z - bs[j].z;
            let d2 = dx * dx + dy * dy + dz * dz;
            let mag = dt / (d2 * sqrt(d2));
            let mj = bs[j].mass * mag;
            let mi = bs[i].mass * mag;
            bs[i].vx = bs[i].vx - dx * mj;
            bs[i].vy = bs[i].vy - dy * mj;
            bs[i].vz = bs[i].vz - dz * mj;
            bs[j].vx = bs[j].vx + dx * mi;
            bs[j].vy = bs[j].vy + dy * mi;
            bs[j].vz = bs[j].vz + dz * mi;
        }
    }
    for &b in bs {
        b.x = b.x + dt * b.vx;
        b.y = b.y + dt * b.vy;
        b.z = b.z + dt * b.vz;
    }
}

fn main() {
    let pi = 3.141592653589793;
    let solar = 4.0 * pi * pi;
    let dpy = 365.24;
    var bs: Body[>..] = [];
    bs.push(Body { 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, solar });
    bs.push(Body { 4.84143144246472090e+00, -1.16032004402742839e+00, -1.03622044471123109e-01, 1.66007664274403694e-03 * dpy, 7.69901118419740425e-03 * dpy, -6.90460016972063023e-05 * dpy, 9.54791938424326609e-04 * solar });
    bs.push(Body { 8.34336671824457987e+00, 4.12479856412430479e+00, -4.03523417114321381e-01, -2.76742510726862411e-03 * dpy, 4.99852801234917238e-03 * dpy, 2.30417297573763929e-05 * dpy, 2.85885980666130812e-04 * solar });
    bs.push(Body { 1.28943695621391310e+01, -1.51111514016986312e+01, -2.23307578892655734e-01, 2.96460137564761618e-03 * dpy, 2.37847173959480950e-03 * dpy, -2.96589568540237556e-05 * dpy, 4.36624404335156298e-05 * solar });
    bs.push(Body { 1.53796971148509165e+01, -2.59193146099879641e+01, 1.79258772950371181e-01, 2.68067772490389322e-03 * dpy, 1.62824170038242295e-03 * dpy, -9.51592254519715870e-05 * dpy, 5.15138902046611451e-05 * solar });
    var px = 0.0;
    var py = 0.0;
    var pz = 0.0;
    for &b in bs {
        px += b.vx * b.mass;
        py += b.vy * b.mass;
        pz += b.vz * b.mass;
    }
    bs[0].vx = -px / solar;
    bs[0].vy = -py / solar;
    bs[0].vz = -pz / solar;
    print((energy(bs) * 1000000000000.0) as i64);
    for s in STEPS { advance(bs, 0.01); }
    print((energy(bs) * 1000000000000.0) as i64);
}

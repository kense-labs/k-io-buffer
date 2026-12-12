namespace io_buffer;

import std;

struct Buffer {
    data: u8[4096] = [0; 4096],
    cap:  i64      = 0,
    head: i64      = 0,
    used: i64      = 0,
}
fn create(capacity: i64) -> Buffer {
    return Buffer { cap: if capacity > 0 && capacity <= 4096 { capacity } else { 0 }, .. };
}
fn write(b: Buffer&, src: const u8[:]) -> bool {
    if b.cap == 0 || src.len > b.cap - b.used { return false; }
    for i in src.len { b.data[(b.head + b.used + i) % b.cap] = src[i]; }
    b.used += src.len;
    return true;
}
fn read(b: Buffer&, dst: u8[:]) -> i64 {
    let n = min(b.used, dst.len);
    if n == 0 { return 0; }
    for i in n { dst[i] = b.data[(b.head + i) % b.cap]; }
    b.head = (b.head + n) % b.cap;
    b.used -= n;
    return n;
}

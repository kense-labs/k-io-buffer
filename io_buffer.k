namespace io_buffer;

import std;

struct Buffer {
    data: u8[4096] = [0; 4096],
    cap:  i64      = 0,
    head: i64      = 0,
    used: i64      = 0,
}
inline fn create(capacity: i64) -> Buffer {
    return Buffer { cap: if capacity > 0 && capacity <= 4096 { capacity } else { 0 }, .. };
}
inline fn write(b: Buffer&, src: const u8[:]) -> bool {
    if b.cap == 0 || src.len > b.cap - b.used { return false; }
    if b.used == 0 && b.head == 0 && src.len <= 4096 {
        let d = b.data[0..src.len];
        let n = if d.len < src.len { d.len } else { src.len };
        for i in n { d[i] = src[i]; }
        b.used = src.len;
        return true;
    }
    let cap = if b.cap < 4096 { b.cap } else { 4096 };
    let raw = b.head + b.used;
    let t0 = if raw >= cap { raw - cap } else { raw };
    let tail = if t0 < 0 { 0 } else if t0 > cap { cap } else { t0 };
    let avail = cap - tail;
    let first = if src.len < avail { src.len } else { avail };
    let end = tail + first;
    if tail >= 0 && tail <= end && end <= 4096 && first >= 0 && first <= src.len {
        let d1 = b.data[tail..end];
        let s1 = src[0..first];
        let n1 = if d1.len < s1.len { d1.len } else { s1.len };
        for i in n1 { d1[i] = s1[i]; }
    }
    let rest = src.len - first;
    if rest > 0 && rest <= 4096 && first >= 0 && first <= src.len {
        let d2 = b.data[0..rest];
        let s2 = src[first..src.len];
        let n2 = if d2.len < s2.len { d2.len } else { s2.len };
        for i in n2 { d2[i] = s2[i]; }
    }
    b.used += src.len;
    return true;
}
inline fn read(b: Buffer&, dst: u8[:]) -> i64 {
    let n = if b.used < dst.len { b.used } else { dst.len };
    if n == 0 { return 0; }
    if b.head == 0 && n > 0 && n <= 4096 {
        let d = dst[0..n];
        let s = b.data[0..n];
        let m = if d.len < s.len { d.len } else { s.len };
        for i in m { d[i] = s[i]; }
        b.used -= n;
        b.head = if b.used == 0 { 0 } else { n };
        return n;
    }
    let cap = if b.cap < 4096 { b.cap } else { 4096 };
    let head = if b.head < 0 { 0 } else if b.head > cap { cap } else { b.head };
    let avail = cap - head;
    let first = if n < avail { n } else { avail };
    let end = head + first;
    if head >= 0 && head <= end && end <= 4096 && first >= 0 && first <= dst.len {
        let d1 = dst[0..first];
        let s1 = b.data[head..end];
        let n1 = if d1.len < s1.len { d1.len } else { s1.len };
        for i in n1 { d1[i] = s1[i]; }
    }
    let rest = n - first;
    if rest > 0 && rest <= 4096 && first >= 0 && first <= n && n <= dst.len {
        let d2 = dst[first..n];
        let s2 = b.data[0..rest];
        let n2 = if d2.len < s2.len { d2.len } else { s2.len };
        for i in n2 { d2[i] = s2[i]; }
    }
    b.used -= n;
    let raw = head + n;
    let nh = if raw >= cap { raw - cap } else { raw };
    b.head = if b.used == 0 { 0 } else { nh };
    return n;
}
inline fn len(b: const Buffer&) -> i64 {
    return b.used;
}
inline fn available(b: const Buffer&) -> i64 {
    return b.cap - b.used;
}
inline fn is_empty(b: const Buffer&) -> bool {
    return b.used == 0;
}
inline fn is_full(b: const Buffer&) -> bool {
    return b.cap > 0 && b.used >= b.cap;
}
inline fn clear(b: Buffer&) {
    b.head = 0;
    b.used = 0;
}
inline fn skip(b: Buffer&, n: i64) -> i64 {
    if n <= 0 || b.used == 0 { return 0; }
    let m = if n < b.used { n } else { b.used };
    let cap = if b.cap < 4096 { b.cap } else { 4096 };
    b.used -= m;
    if b.used == 0 {
        b.head = 0;
    } else {
        let raw = b.head + m;
        b.head = if raw >= cap { raw - cap } else { raw };
    }
    return m;
}
inline fn peek(b: const Buffer&, dst: u8[:]) -> i64 {
    let n = if b.used < dst.len { b.used } else { dst.len };
    if n == 0 { return 0; }
    if b.head == 0 && n > 0 && n <= 4096 {
        let d = dst[0..n];
        let s = b.data[0..n];
        let m = if d.len < s.len { d.len } else { s.len };
        for i in m { d[i] = s[i]; }
        return n;
    }
    let cap = if b.cap < 4096 { b.cap } else { 4096 };
    let head = if b.head < 0 { 0 } else if b.head > cap { cap } else { b.head };
    let avail = cap - head;
    let first = if n < avail { n } else { avail };
    let end = head + first;
    if head >= 0 && head <= end && end <= 4096 && first >= 0 && first <= dst.len {
        let d1 = dst[0..first];
        let s1 = b.data[head..end];
        let n1 = if d1.len < s1.len { d1.len } else { s1.len };
        for i in n1 { d1[i] = s1[i]; }
    }
    let rest = n - first;
    if rest > 0 && rest <= 4096 && first >= 0 && first <= n && n <= dst.len {
        let d2 = dst[first..n];
        let s2 = b.data[0..rest];
        let n2 = if d2.len < s2.len { d2.len } else { s2.len };
        for i in n2 { d2[i] = s2[i]; }
    }
    return n;
}

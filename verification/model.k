import std;
import io_buffer from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for cap in 1..9 {
        for used in 0..cap + 1 {
            for n in 10 {
                var b = io_buffer::create(cap);
                let prefix = "ABCDEFGH"[..used];
                let suffix = "123456789"[..n];
                assert(io_buffer::write(b, prefix));
                let expected = used + n <= cap;
                let ok = io_buffer::write(b, suffix);
                var dst: u8[18] = [0; 18];
                let size = io_buffer::read(b, dst[..]);
                law(k, expected, ok, size == (if expected { used + n } else { used }) && dst[..used] == prefix && (!expected || dst[used..used + n] == suffix) && b.used == 0);
                k += 1;
            }
        }
    }
}

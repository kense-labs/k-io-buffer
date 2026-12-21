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
                var pk: u8[18] = [0; 18];
                let expected_len = if expected { used + n } else { used };
                let psize = io_buffer::peek(b, pk[..]);
                let meta_ok = io_buffer::len(b) == expected_len
                    && io_buffer::available(b) == cap - expected_len
                    && io_buffer::is_empty(b) == (expected_len == 0)
                    && io_buffer::is_full(b) == (expected_len == cap)
                    && psize == expected_len;
                let size = io_buffer::read(b, dst[..]);
                law(k, expected, ok, meta_ok && size == expected_len && dst[..used] == prefix && (!expected || dst[used..used + n] == suffix) && pk[..psize] == dst[..size] && io_buffer::is_empty(b));
                k += 1;
            }
        }
    }
    for cap in 2..7 {
        var b = io_buffer::create(cap);
        assert(io_buffer::write(b, "ABCDEF"[..cap]));
        let skipped = io_buffer::skip(b, 2);
        var rem: u8[6] = [0; 6];
        let r = io_buffer::read(b, rem[..]);
        io_buffer::clear(b);
        law(k, true, skipped == 2 && r == cap - 2, io_buffer::is_empty(b) && rem[..r] == "ABCDEF"[2..cap]);
        k += 1;
    }
}

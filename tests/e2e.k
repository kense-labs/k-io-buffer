import std;
import io_buffer from "..";

fn main() {
    var b = io_buffer::create(4);
    assert(io_buffer::write(b, "abcd"));
    assert(!io_buffer::write(b, "e"));
    var dst: u8[4] = [0; 4];
    assert(io_buffer::read(b, dst[..]) == 4 && dst[..] == "abcd" && b.used == 0);
    assert(io_buffer::write(b, "abc") && io_buffer::read(b, dst[..2]) == 2 && io_buffer::write(b, "def"));
    assert(io_buffer::read(b, dst[..]) == 4 && dst[..] == "cdef");
    var invalid = io_buffer::create(4097);
    assert(!io_buffer::write(invalid, "x"));

    var b2 = io_buffer::create(6);
    assert(io_buffer::is_empty(b2) && !io_buffer::is_full(b2));
    assert(io_buffer::len(b2) == 0 && io_buffer::available(b2) == 6);
    assert(io_buffer::write(b2, "abcdef"));
    assert(io_buffer::is_full(b2) && io_buffer::len(b2) == 6 && io_buffer::available(b2) == 0);
    var p: u8[4] = [0; 4];
    assert(io_buffer::peek(b2, p[..]) == 4 && p[..] == "abcd" && io_buffer::len(b2) == 6);
    assert(io_buffer::skip(b2, 2) == 2 && io_buffer::len(b2) == 4 && io_buffer::available(b2) == 2);
    assert(io_buffer::write(b2, "gh"));
    assert(io_buffer::peek(b2, p[..]) == 4 && p[..] == "cdef");
    assert(io_buffer::skip(b2, 3) == 3 && io_buffer::peek(b2, p[..3]) == 3 && p[..3] == "fgh");
    io_buffer::clear(b2);
    assert(io_buffer::is_empty(b2) && io_buffer::available(b2) == 6);
    print("E2E OK");
}

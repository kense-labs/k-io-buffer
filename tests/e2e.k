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
    print("E2E OK");
}

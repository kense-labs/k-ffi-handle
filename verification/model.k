import std;
import ffi_handle from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn dispose(raw: i64) -> i64 { return if raw % 2 == 0 { 0 } else { 42 }; }
fn main() {
    var k = 0;
    for raw in 1..17 { for gen in 3 { for slot in -1..2 {
        var t = ffi_handle::Registry { .. }; var h = ffi_handle::Handle { .. }; assert(ffi_handle::adopt(t, raw, h) == 0);
        let request = ffi_handle::Handle { slot, gen }; let valid = gen == 1 && slot == 0;
        let rc = ffi_handle::drop_handle(t, request, borrow_callable<fn& (i64) -> i64>(dispose));
        let post = if valid { t.used == 0 && ffi_handle::drop_handle(t, h, borrow_callable<fn& (i64) -> i64>(dispose)) == 3 && rc == (if raw % 2 == 0 { 0 } else { 4 }) } else { rc == 3 && t.used == 1 && t.values[0] == raw };
        law(k, valid && raw % 2 == 0, rc == 0, post); k += 1;
    } } }
}

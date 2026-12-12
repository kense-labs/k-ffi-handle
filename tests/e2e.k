import std;
import ffi_handle from "..";
import net;
fn release(raw: i64) -> i64 { net::close(raw); return 0; }
fn inspect(raw: i64) -> i64 { return net::local_port(raw); }
fn main() {
    var table = ffi_handle::Registry { .. }; var key = ffi_handle::Handle { .. };
    assert(ffi_handle::adopt(table, 0, key) == 1);
    let l = net::listen_tcp("127.0.0.1", 0); assert(l > 0 && ffi_handle::adopt(table, l, key) == 0);
    var other = ffi_handle::Handle { .. }; assert(ffi_handle::adopt(table, l, other) == 2);
    var port: i64 = 0; assert(ffi_handle::with_handle(table, key, borrow_callable<fn& (i64) -> i64>(inspect), port) == 0 && port == net::local_port(l));
    assert(ffi_handle::drop_handle(table, key, borrow_callable<fn& (i64) -> i64>(release)) == 0);
    let rc = ffi_handle::drop_handle(table, key, borrow_callable<fn& (i64) -> i64>(release));
    assert(ffi_handle::handle_diagnostic(rc) == "invalid handle" && table.used == 0);
    let next = net::listen_tcp("127.0.0.1", 0); assert(next > 0 && ffi_handle::adopt(table, next, other) == 0);
    let old = port; assert(ffi_handle::with_handle(table, key, borrow_callable<fn& (i64) -> i64>(inspect), port) == 3 && port == old);
    assert(ffi_handle::drop_handle(table, other, borrow_callable<fn& (i64) -> i64>(release)) == 0);
    print("E2E OK");
}

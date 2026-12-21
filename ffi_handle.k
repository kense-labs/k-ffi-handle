namespace ffi_handle;
import std;
struct Handle { slot: i64 = -1, generation: i64 = 0 }
root struct Registry { values: i64[64] = [0; 64], epochs: i64[64] = [0; 64], used: i64 = 0 }
inline fn handle_diagnostic(rc: i64) -> const u8[:] {
    let messages = ["ok", "null or negative handle", "duplicate or full", "invalid handle", "release reported failure"];
    if rc < 0 || rc >= messages.len { return "invalid status"; } return messages[rc];
}
inline fn adopt(t: Registry&, raw: i64, out: Handle&) -> i64 {
    if raw <= 0 { return 1; }
    var free = -1;
    for i in 64 {
        if t.values[i] == raw { return 2; }
        if t.values[i] == 0 && free < 0 && t.epochs[i] < 9223372036854775807 { free = i; }
    }
    if free < 0 { return 2; }
    let fi = free & 63;
    t.values[fi] = raw; t.epochs[fi] += 1; t.used += 1;
    out = Handle { free, t.epochs[fi] }; return 0;
}
inline fn valid(t: const Registry&, h: Handle) -> bool {
    return h.slot >= 0 && h.slot < 64 && t.values[h.slot] > 0 && h.generation == t.epochs[h.slot];
}
inline fn with_handle(t: const Registry&, h: Handle, call: fn& (i64) -> i64, out: i64&) -> i64 {
    if !valid(t, h) { return 3; } out = call(t.values[h.slot & 63]); return 0;
}
inline fn drop_handle(t: Registry&, h: Handle, release: fn& (i64) -> i64) -> i64 {
    if !valid(t, h) { return 3; }
    let si = h.slot & 63;
    let value = t.values[si]; t.values[si] = 0; t.used -= 1;
    if release(value) != 0 { return 4; } return 0;
}

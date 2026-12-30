const std = @import("std");

pub fn Bounded(comptime T: type, comptime size: usize) type {
    return struct {
        len: usize = 0,
        buffer: [capacity]T = undefined,

        pub const capacity = size;

        pub fn push(bounded: *Bounded(T, capacity), item: T) void {
            if (bounded.len == capacity) {
                if (std.debug.runtime_safety) {
                    std.debug.panic("bounded capacity {d} exceeded", .{capacity});
                }
                // we silently drop items past capacity
                // - maybe just return error.OutOfCapacity or something
                return;
            }
            bounded.buffer[bounded.len] = item;
            bounded.len += 1;
        }

        pub fn items(bounded: *const Bounded(T, capacity)) []const T {
            return bounded.buffer[0..bounded.len];
        }
    };
}

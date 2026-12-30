pub const State = @import("game.zig").State;

test {
    @import("std").testing.refAllDecls(@This());
}
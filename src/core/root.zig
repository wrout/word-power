pub const Command = @import("command.zig").Command;
pub const Commands = @import("command.zig").Commands;
pub const Game = @import("game.zig").Game;
pub const Input = @import("input.zig").Input;
pub const State = @import("game.zig").State;

test {
    @import("std").testing.refAllDecls(@This());
    _ = @import("bounded.zig");
}

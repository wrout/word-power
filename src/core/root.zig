pub const Command = @import("command.zig").Command;
pub const Commands = @import("command.zig").Commands;
pub const content = @import("content.zig");
pub const Config = @import("config.zig").Config;
pub const Game = @import("game.zig").Game;
pub const Input = @import("input.zig").Input;
pub const State = @import("game.zig").State;
pub const Team = @import("team.zig").Team;

test {
    @import("std").testing.refAllDecls(@This());
    _ = @import("bounded.zig");
    _ = @import("cartridge.zig");
}

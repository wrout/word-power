const Bounded = @import("bounded.zig").Bounded;

pub const Command = union(enum) {
    show: []const u8,
};

pub const Commands = Bounded(Command, 8);

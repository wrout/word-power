const Bounded = @import("bounded.zig").Bounded;

pub const Command = union(enum) {
    show: []const u8,
    team_one_won,
    team_two_won,
};

pub const Commands = Bounded(Command, 8);

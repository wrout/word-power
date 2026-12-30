const Bounded = @import("bounded.zig").Bounded;
const Team = @import("team.zig").Team;

pub const Command = union(enum) {
    team_won: Team,
};

pub const Commands = Bounded(Command, 8);

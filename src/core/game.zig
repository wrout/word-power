const Commands = @import("command.zig").Commands;
const Config = @import("config.zig").Config;
const Input = @import("input.zig").Input;
const Team = @import("team.zig").Team;

pub const State = enum {
    idle,
    playing,
    won,
};

pub const Game = struct {
    state: State = .idle,
    one: Team = .{},
    two: Team = .{},

    pub fn step(game: *Game, config: Config, input: Input) Commands {
        var commands = Commands{};
        switch (input) {
            .go => switch (game.state) {
                .idle => game.state = .playing,
                .playing => {},
                .won => {
                    game.one = .{};
                    game.two = .{};
                    game.state = .idle;
                },
            },
            .stop => switch (game.state) {
                .idle => {},
                .playing => game.state = .idle,
                .won => {},
            },
            .team_point_one => switch (game.state) {
                .idle => {
                    game.point(&game.one, config);
                    if (game.state == .won) commands.push(.team_one_won);
                },
                .playing => {},
                .won => {},
            },
            .team_point_two => switch (game.state) {
                .idle => {
                    game.point(&game.two, config);
                    if (game.state == .won) commands.push(.team_two_won);
                },
                .playing => {},
                .won => {},
            },
        }
        return commands;
    }

    fn point(game: *Game, team: *Team, config: Config) void {
        team.point();
        if (team.won(config.win_score)) {
            game.state = .won;
        }
    }
};

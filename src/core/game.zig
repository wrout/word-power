const Commands = @import("command.zig").Commands;
const Config = @import("config.zig").Config;
const content = @import("content.zig");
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
    word_index: u16 = 0,
    rng: u32 = 0x1234_5678,

    pub fn step(game: *Game, config: Config, input: Input, cart: content.Cartridge) Commands {
        var commands = Commands{};
        switch (input) {
            .go => switch (game.state) {
                .idle => {
                    game.state = .playing;
                    game.deal(cart, &commands);
                },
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
            .next_word => switch (game.state) {
                .idle => {},
                .playing => game.deal(cart, &commands),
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

    fn deal(game: *Game, cart: content.Cartridge, commands: *Commands) void {
        game.rng ^= game.rng << 13;
        game.rng ^= game.rng >> 17;
        game.rng ^= game.rng << 5;
        // multiply-high instead of %: 8-bit targets have no divider and no libgcc
        game.word_index = @intCast((@as(u32, game.rng >> 16) * @as(u32, cart.count())) >> 16);
        commands.push(.{ .show = cart.word(game.word_index).? });
    }
};

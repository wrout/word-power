const Commands = @import("command.zig").Commands;
const Input = @import("input.zig").Input;

pub const State = enum {
    idle,
    playing,
    won,
};

pub const Game = struct {
    state: State = .idle,

    pub fn step(game: *Game, input: Input) Commands {
        const commands = Commands{};
        switch (input) {
            .go => switch (game.state) {
                .idle => game.state = .playing,
                .playing => {},
                .won => game.state = .idle,
            },
            .stop => switch (game.state) {
                .idle => {},
                .playing => game.state = .idle,
                .won => {},
            },
        }
        return commands;
    }
};

const Input = @import("input.zig").Input;

pub const State = enum {
    idle,
    playing,
    won,
};

pub const Game = struct {
    state: State = .idle,

    pub fn step(game: *Game, input: Input) void {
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
    }
};

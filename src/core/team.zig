pub const Team = struct {
    score: usize = 0,

    pub fn point(team: *Team) void {
        team.score += 1;
    }

    pub fn won(team: Team, win_score: u8) bool {
        return team.score >= win_score;
    }
};

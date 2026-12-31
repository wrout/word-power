const reg = @import("registers.zig");

pub fn init() void {
    // gpio 13 for onboard led
    reg.DDRB.modify(.{ .pb5 = .output });
}

pub fn toggle() void {
    const pb5 = reg.PORTB.read().pb5;
    const next: @TypeOf(pb5) = if (pb5 == .high) .low else .high;
    reg.PORTB.modify(.{ .pb5 = next });
}

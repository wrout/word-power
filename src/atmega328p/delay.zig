const reg = @import("registers.zig");

pub noinline fn init() void {
    reg.TCCR1A.write(.{});
    reg.TCCR1B.write(.{ .wgm12 = .yes, .cs = .div8 });
}

pub noinline fn sleep_us(us: u32) void {
    var total_us = us;
    while (total_us != 0) {
        const this_delay: u16 = if (total_us > 32767) 32767 else @intCast(total_us);
        reg.OCR1A.write(2 * this_delay - 1);
        reg.TCNT1.write(0);
        reg.TIFR1.write(.{ .ocf1a = .yes });
        while (reg.TIFR1.read().ocf1a == .no) {}
        total_us -= this_delay;
    }
}

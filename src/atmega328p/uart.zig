const reg = @import("registers.zig");
const uart = @import("peripheral").uart;

const clock_hz: u32 = 16_000_000;

// we dont really use this since everything is done through mmio
var ctx: void = {};

fn tx_ready(_: *anyopaque) bool {
    return reg.UCSR0A.read().udre0 == .empty;
}

fn write(_: *anyopaque, byte: u8) void {
    reg.UDR0.write(byte);
}

// lives in flash
// - must be copied to sram since avr llvm uses ld instr
pub const vtable: uart.Vtable = .{
    .tx_ready = tx_ready,
    .write = write,
};

pub fn init(comptime baud: u32) uart.Uart {
    const ubrr: u16 = @intCast(clock_hz / (16 * baud) - 1);
    reg.UBRR0H.write(.{ .ubrr11_8 = @as(u4, @intCast(ubrr >> 8)) });
    reg.UBRR0L.write(@as(u8, @intCast(ubrr)));
    reg.UCSR0C.write(.{ .ucsz = .eight, .umsel = .asynchronous, .upm = .disabled });
    reg.UCSR0B.modify(.{ .txen0 = .enabled });
    return uart.Uart.init(&ctx, &vtable);
}

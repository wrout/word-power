const registers = @import("registers.zig");

export fn main() noreturn {
    while (true) {
        asm volatile ("nop");
    }
}

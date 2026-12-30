pub fn Uart(comptime platform: type) type {
    return struct {
        pub const init = platform.init;

        pub fn tx(c: u8) void {
            while (!platform.tx_ready()) {
                asm volatile ("nop");
            }
            platform.write(c);
        }
    };
}

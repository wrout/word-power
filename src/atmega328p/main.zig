const led = @import("led.zig");
const delay = @import("delay.zig");

fn setup() void {
    led.init();
    delay.init();
}

fn loop() noreturn {
    while (true) {
        led.toggle();
        delay.sleep_us(500000);
    }
}

export fn main() noreturn {
    setup();
    loop();
}

const led = @import("led.zig");
const uart = @import("uart.zig");
const delay = @import("delay.zig");
const peripheral = @import("peripheral");

var serial: peripheral.uart.Uart = undefined;

fn setup() void {
    led.init();
    delay.init();
    serial = uart.init(9600);
    for ("setup finished\r\n") |c| serial.tx(c);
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

pub const Vtable = struct {
    tx_ready: *const fn (ctx: *anyopaque) bool,
    write: *const fn (ctx: *anyopaque, byte: u8) void,
};

pub const Uart = struct {
    ctx: *anyopaque,
    vtable: *const Vtable,

    pub fn init(ctx: *anyopaque, vtable: *const Vtable) Uart {
        return .{
            .ctx = ctx,
            .vtable = vtable
        };
    }

    pub fn tx(self: Uart, c: u8) void {
        while (!self.vtable.tx_ready(self.ctx)) {
            // todo maybe add a spin hint fn to the vtable interface
            asm volatile ("nop");
        }
        self.vtable.write(self.ctx, c);
    }
};

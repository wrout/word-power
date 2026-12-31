const std = @import("std");

// https://www.scattered-thoughts.net/writing/mmio-in-zig/
pub fn Register(comptime Repr: type) type {
    const Raw = @Int(.unsigned, @bitSizeOf(Repr));
    return struct {
        raw_ptr: *volatile Raw,

        const Self = @This();

        pub fn init(address: usize) Self {
            return .{ .raw_ptr = @as(*volatile Raw, @ptrFromInt(address)) };
        }

        pub fn read(self: Self) Repr {
            return @bitCast(self.raw_ptr.*);
        }

        pub fn write(self: Self, value: Repr) void {
            self.raw_ptr.* = @bitCast(value);
        }

        pub fn modify(self: Self, value: anytype) void {
            // fail if field isnt part of the internal repr
            const names = @typeInfo(@TypeOf(value)).@"struct".field_names;
            comptime for (names) |name| {
                if (!@hasField(Repr, name)) {
                    @compileError("unknown field " ++ name);
                }
            };
            var result = self.read();
            inline for (names) |name| {
                @field(result, name) = @field(value, name);
            }
            self.write(result);
        }
    };
}

pub const Udr0 = u8;
comptime {
    std.debug.assert(@bitSizeOf(Udr0) == 8);
}

pub const UDR0 = Register(Udr0).init(0xC6);

const Ucsr0a = bitpack struct {
    mpcm0: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
    u2x0: enum(u1) {
        normal = 0,
        double = 1,
    } = .normal,
    upe0: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    dor0: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    fe0: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    udre0: enum(u1) {
        full = 0,
        empty = 1,
    } = .full,
    txc0: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    rxc0: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
};
comptime {
    std.debug.assert(@bitSizeOf(Ucsr0a) == 8);
}

pub const UCSR0A = Register(Ucsr0a).init(0xC0);

const Ucsr0b = bitpack struct {
    txb80: enum(u1) {
        zero = 0,
        one = 1,
    } = .zero,
    rxb80: enum(u1) {
        zero = 0,
        one = 1,
    } = .zero,
    ucsz02: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    txen0: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
    rxen0: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
    udrie0: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
    txcie0: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
    rxcie0: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
};
comptime {
    std.debug.assert(@bitSizeOf(Ucsr0b) == 8);
}

pub const UCSR0B = Register(Ucsr0b).init(0xC1);

const Ucsr0c = bitpack struct {
    ucpol0: enum(u1) {
        rising = 0,
        falling = 1,
    } = .rising,
    ucsz: enum(u2) {
        five = 0,
        six = 1,
        seven = 2,
        eight = 3,
    } = .eight,
    usbs0: enum(u1) {
        one = 0,
        two = 1,
    } = .one,
    upm: enum(u2) {
        disabled = 0,
        reserved = 1,
        even = 2,
        odd = 3,
    } = .disabled,
    umsel: enum(u2) {
        asynchronous = 0,
        synchronous = 1,
        reserved = 2,
        mspm = 3,
    } = .asynchronous,
};
comptime {
    std.debug.assert(@bitSizeOf(Ucsr0c) == 8);
}

pub const UCSR0C = Register(Ucsr0c).init(0xC2);

const Ubrr0l = u8;
comptime {
    std.debug.assert(@bitSizeOf(Ubrr0l) == 8);
}

pub const UBRR0L = Register(Ubrr0l).init(0xC4);

const Ubbrr0h = bitpack struct {
    ubrr11_8: u4 = 0,
    _unused4: u4 = 0,
};
comptime {
    std.debug.assert(@bitSizeOf(Ubbrr0h) == 8);
}

pub const UBRR0H = Register(Ubbrr0h).init(0xC5);

const Tifr1 = bitpack struct {
    tov1: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    ocf1a: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    ocf1b: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    _unused3: u2 = 0,
    icf1: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    _unused6: u2 = 0,
};
comptime {
    std.debug.assert(@bitSizeOf(Tifr1) == 8);
}

pub const TIFR1 = Register(Tifr1).init(0x36);

const Tcnt1 = u16;
comptime {
    std.debug.assert(@bitSizeOf(Tcnt1) == 16);
}

pub const TCNT1 = Register(Tcnt1).init(0x84);

const Tccr1a = bitpack struct {
    wgm10: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    wgm11: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    _unused2: u2 = 0,
    com1b: enum(u2) {
        normal = 0,
        toggle = 1,
        clear = 2,
        set = 3,
    } = .normal,
    com1a: enum(u2) {
        normal = 0,
        toggle = 1,
        clear = 2,
        set = 3,
    } = .normal,
};
comptime {
    std.debug.assert(@bitSizeOf(Tccr1a) == 8);
}

pub const TCCR1A = Register(Tccr1a).init(0x80);

const Tccr1b = bitpack struct {
    cs: enum(u3) {
        stopped = 0,
        div1 = 1,
        div8 = 2,
        div64 = 3,
        div256 = 4,
        div1024 = 5,
        ext_falling = 6,
        ext_rising = 7,
    } = .stopped,
    wgm12: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    wgm13: enum(u1) {
        no = 0,
        yes = 1,
    } = .no,
    _unused5: u1 = 0,
    ices1: enum(u1) {
        falling = 0,
        rising = 1,
    } = .falling,
    icnc1: enum(u1) {
        disabled = 0,
        enabled = 1,
    } = .disabled,
};
comptime {
    std.debug.assert(@bitSizeOf(Tccr1b) == 8);
}

pub const TCCR1B = Register(Tccr1b).init(0x81);

const Ocr1a = u16;
comptime {
    std.debug.assert(@bitSizeOf(Ocr1a) == 16);
}

pub const OCR1A = Register(Ocr1a).init(0x88);

pub const Ddrb = bitpack struct {
    pb0: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb1: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb2: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb3: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb4: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb5: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb6: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
    pb7: enum(u1) {
        input = 0,
        output = 1,
    } = .input,
};
comptime {
    std.debug.assert(@bitSizeOf(Ddrb) == 8);
}

pub const DDRB = Register(Ddrb).init(0x24);

pub const Portb = bitpack struct {
    pb0: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb1: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb2: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb3: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb4: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb5: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb6: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
    pb7: enum(u1) {
        low = 0,
        high = 1,
    } = .low,
};
comptime {
    std.debug.assert(@bitSizeOf(Portb) == 8);
}

pub const PORTB = Register(Portb).init(0x25);

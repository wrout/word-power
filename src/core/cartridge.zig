const std = @import("std");

pub const LoadError = error{
    Invalid,
    NoContent,
    WordTooLong,
};

// wire format in bytes, little endian;
// 0..4 magic "WORD"
// 4..6 word_count (u16)
// 6..8 category name offset (u16, into pool)
// 8    category name length
// 9..  word_count * { offset (u16), length (u8) } (into pool)
// ...  pool (word/category bytes)
// - todo maybe just add +32 bytes onto header for fixed category name?

const Magic = enum(u32) {
    // the ascii bytes for 'WORD' in native order...
    word = 0x4452_4F57,
};

const Header = bitpack struct {
    magic: Magic,
    word_count: u16,
    category_offset: u16,
    category_len: u8,
};

const Entry = bitpack struct {
    off: u16,
    len: u8,
};

fn byte_len(comptime T: type) usize {
    return @bitSizeOf(T) / 8;
}

fn header_from(bytes: []const u8) Header {
    var raw: [byte_len(Header)]u8 = undefined;
    @memcpy(&raw, bytes[0..byte_len(Header)]);
    return @bitCast(raw);
}

fn entry_from(bytes: []const u8, at: usize) Entry {
    var raw: [byte_len(Entry)]u8 = undefined;
    @memcpy(&raw, bytes[at..][0..byte_len(Entry)]);
    return @bitCast(raw);
}

pub const Cartridge = struct {
    header: Header,
    entries: []const u8,
    pool: []const u8,

    pub fn count(self: *const Cartridge) u16 {
        return self.header.word_count;
    }

    pub fn name(self: *const Cartridge) []const u8 {
        return self.pool[self.header.category_offset..][0..self.header.category_len];
    }

    pub fn word(self: *const Cartridge, index: u16) ?[]const u8 {
        if (index >= self.header.word_count) return null;
        const e = entry_from(self.entries, @as(usize, index) * byte_len(Entry));
        return self.pool[e.off..][0..e.len];
    }
};

pub const Loader = struct {
    pub fn decode(bytes: []const u8) LoadError!Cartridge {
        if (bytes.len < byte_len(Header)) return error.NoContent;
        // we assume that, after passing the magic test, the bytes are valid
        if (!std.mem.eql(u8, bytes[0..byte_len(Magic)], "WORD")) return error.Invalid;
        const header = header_from(bytes);
        if (header.word_count == 0) return error.NoContent;
        // divide for overflow
        if (@as(usize, header.word_count) > (bytes.len - byte_len(Header)) / byte_len(Entry)) return error.Invalid;
        const entries_end = byte_len(Header) + @as(usize, header.word_count) * byte_len(Entry);
        const payload = bytes.len - entries_end;
        if (@as(usize, header.category_offset) + header.category_len > payload) return error.Invalid;
        for (0..header.word_count) |i| {
            const e = entry_from(bytes, byte_len(Header) + i * byte_len(Entry));
            if (@as(usize, e.off) + e.len > payload) return error.Invalid;
        }
        return Cartridge{
            .header = header,
            .entries = bytes[byte_len(Header)..entries_end],
            .pool = bytes[entries_end..],
        };
    }

    pub fn encode(allocator: std.mem.Allocator, category: []const u8, words: []const []const u8) ![]u8 {
        if (words.len > 0xFFFF) return error.WordTooLong;
        if (category.len > 0xFF) return error.WordTooLong;
        // should consider just keeping a fixed piece of header reserved for category name...
        var pool_len = category.len;
        for (words) |w| {
            if (w.len > 0xFF) return error.WordTooLong;
            pool_len += w.len;
        }
        if (pool_len > 0xFFFF) return error.WordTooLong;
        const entries_end = byte_len(Header) + words.len * byte_len(Entry);
        const buf = try allocator.alloc(u8, entries_end + pool_len);
        const header = Header{
            .magic = .word,
            .word_count = @intCast(words.len),
            .category_offset = 0,
            .category_len = @intCast(category.len),
        };
        const header_bytes: [byte_len(Header)]u8 = @bitCast(header);
        @memcpy(buf[0..byte_len(Header)], &header_bytes);
        const pool = buf[entries_end..];
        @memcpy(pool[0..category.len], category);
        var off: u16 = @intCast(category.len);
        for (words, 0..) |w, i| {
            // wire format is le so we can just memcpy shit inplace
            const e = Entry{ .off = off, .len = @intCast(w.len) };
            const e_bytes: [byte_len(Entry)]u8 = @bitCast(e);
            const at = byte_len(Header) + i * byte_len(Entry);
            @memcpy(buf[at..][0..byte_len(Entry)], &e_bytes);
            @memcpy(pool[off..][0..w.len], w);
            off += e.len;
        }
        return buf;
    }
};

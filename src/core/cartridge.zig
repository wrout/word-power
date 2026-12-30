const std = @import("std");

pub const LoadError = error{
    Invalid,
    NoContent,
    WordTooLong,
};

// wire format in bytes;
// 0..4 magic "WORD"
// 4    word_count high byte
// 5    word_count low byte
// 6    category name offset high byte (into pool)
// 7    category name offset low byte (into pool)
// 8    category name length
// 9..  word_count * { offset high, offset low, length } (into pool)
// ...  pool (word/category bytes)
// - todo maybe just add +32 bytes onto header for fixed category name?
const magic = "WORD";
const header_len = 9;
const entry_len = 3;

const Entry = struct {
    off: u16,
    len: u8,
};

fn read_pair(bytes: []const u8, at: usize) u16 {
    return (@as(u16, bytes[at]) << 8) + @as(u16, bytes[at + 1]);
}

fn read_count(bytes: []const u8) u16 {
    return read_pair(bytes, 4);
}

fn read_category(bytes: []const u8) Entry {
    return .{ .off = read_pair(bytes, 6), .len = bytes[8] };
}

fn read_entry(bytes: []const u8, index: usize) Entry {
    const at = header_len + index * entry_len;
    return .{ .off = read_pair(bytes, at), .len = bytes[at + 2] };
}

fn pool_start(bytes: []const u8) usize {
    return header_len + @as(usize, read_count(bytes)) * entry_len;
}

fn slice(bytes: []const u8, e: Entry) []const u8 {
    return bytes[pool_start(bytes) + e.off ..][0..e.len];
}

pub const Cartridge = struct {
    bytes: []const u8,

    pub fn count(self: *const Cartridge) u16 {
        return read_count(self.bytes);
    }

    pub fn name(self: *const Cartridge) []const u8 {
        return slice(self.bytes, read_category(self.bytes));
    }

    pub fn word(self: *const Cartridge, index: u16) ?[]const u8 {
        // todo cartridge loader so we can parse out these checks...
        if (self.bytes.len < header_len) return null;
        if (self.bytes.len < pool_start(self.bytes)) return null;
        if (index >= self.count()) return null;
        const e = read_entry(self.bytes, index);
        if (@as(usize, e.off) + e.len > self.bytes.len - pool_start(self.bytes)) return null;
        return slice(self.bytes, e);
    }
};

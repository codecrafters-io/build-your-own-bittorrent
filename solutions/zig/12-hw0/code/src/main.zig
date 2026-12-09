const std = @import("std");

fn decode(allocator: std.mem.Allocator, encoded: []const u8) ![]const u8 {
    const output = try allocator.alloc(u8, encoded.len);
    var index: usize = 0;
    var length: usize = 0;
    while (index < encoded.len) : (index += 1) {
        output[length] = if (encoded[index] == '%') value: {
            if (index + 2 >= encoded.len) return error.InvalidEscape;
            const byte = try std.fmt.parseInt(u8, encoded[index + 1 .. index + 3], 16);
            index += 2;
            break :value byte;
        } else if (encoded[index] == '+') ' ' else encoded[index];
        length += 1;
    }
    return output[0..length];
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    if (args.len != 3 or !std.mem.eql(u8, args[1], "magnet_parse") or !std.mem.startsWith(u8, args[2], "magnet:?")) return error.InvalidArguments;
    const link = args[2][8..];
    const query = link[0 .. std.mem.indexOfScalar(u8, link, '#') orelse link.len];
    var fields = std.mem.splitScalar(u8, query, '&');
    var tracker: []const u8 = "";
    var hash: ?[]const u8 = null;
    while (fields.next()) |field| {
        const separator = std.mem.indexOfScalar(u8, field, '=') orelse continue;
        const key = try decode(allocator, field[0..separator]);
        const value = try decode(allocator, field[separator + 1 ..]);
        if (std.mem.eql(u8, key, "tr")) tracker = value;
        if (std.mem.eql(u8, key, "xt") and std.mem.startsWith(u8, value, "urn:btih:")) hash = value[9..];
    }
    const info_hash = hash orelse return error.MissingInfoHash;
    if (info_hash.len == 0) return error.MissingInfoHash;
    var stdout = std.Io.File.stdout().writer(init.io, &.{});
    try stdout.interface.print("Tracker URL: {s}\nInfo Hash: {s}\n", .{tracker, info_hash});
}

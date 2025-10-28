const std = @import("std");

pub fn main() !void {
    var alloc = std.heap.DebugAllocator(.{}).init;
    defer _ = alloc.deinit();
    const da = alloc.allocator();

    var buff: [64]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&buff);

    var allocating_writer = std.Io.Writer.Allocating.init(da);
    defer allocating_writer.deinit();

    std.debug.print("db > ", .{});
    while (stdin_reader.interface.streamDelimiter(&allocating_writer.writer, '\n')) |_| {
        const line = allocating_writer.written();

        if (std.mem.eql(u8, line, ".exit")) {
            break;
        } else {
            std.debug.print("Unrecognized command: {s}\n", .{line});
        }
        allocating_writer.clearRetainingCapacity();
        stdin_reader.interface.toss(1);
        std.debug.print("db > ", .{});
    } else |err| {
        std.debug.print("an error occurred: {any}\n", .{err});
    }
}

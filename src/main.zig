pub fn main() !void {}

const std = @import("std");
const cpu = @import("cpu.zig");
const bus = @import("bus.zig");

test "init CPU" {
    var b = bus{};
    const c: cpu = .init(&b);
    try std.testing.expectEqual(c.status, cpu.Status{ .U = 1 });
}

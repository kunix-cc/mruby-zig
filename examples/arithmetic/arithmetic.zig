const std = @import("std");
const m = @import("mruby_zig");

pub fn main(init: std.process.Init) !void {
    _ = init;

    var vm = try m.VM.init();
    defer vm.deinit();

    // The minimal configuration has no IO gem, so check the result in Ruby
    // and print from Zig instead of calling Ruby's puts.
    try vm.eval(
        \\result = 6 * 7
        \\raise "unexpected result" unless result == 42
    );
    // TODO
    std.debug.print("Ruby calculation succeeded: 6 * 7 = 42\n", .{});
}

const std = @import("std");
const m = @import("mruby_zig");

pub fn main(init: std.process.Init) !void {
    _ = init;

    var vm = try m.VM.init();
    defer vm.deinit();

    try vm.eval_file("examples/hello/hello.rb");
    try vm.eval(
        \\puts "Hello from example.zig!"
    );
}

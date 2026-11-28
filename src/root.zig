const m = @import("mruby");

pub const VM = struct {
    state: *m.mrb_state,

    pub fn init() !VM {
        const state = m.mrb_open() orelse return error.InitFailed;
        errdefer m.mrb_close(state);

        if (has_error(state)) {
            return error.InitFailed;
        }
        return .{
            .state = state,
        };
    }

    pub fn deinit(self: *VM) void {
        m.mrb_close(self.state);
    }

    pub fn eval(self: *VM, source: [*c]const u8) !void {
        _ = m.mrb_load_string(self.state, source);
        if (has_error(self.state)) {
            return error.ExecutionFailed;
        }
    }

    pub fn eval_file(self: *VM, file_path: [*c]const u8) !void {
        const file = m.fopen(file_path, "r") orelse return error.FileOpenFailed;
        defer _ = m.fclose(file);
        _ = m.mrb_load_file(self.state, file);
        if (has_error(self.state)) {
            return error.ExecutionFailed;
        }
    }

    fn has_error(state: *m.mrb_state) bool {
        m.mrb_print_error(state);
        return m.mrb_check_error(state);
    }
};

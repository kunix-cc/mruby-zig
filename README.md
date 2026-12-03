# mruby-zig

## Requirements

- Zig 0.17.0 or later
- Ruby and Rake, available as `ruby` and `rake` on `PATH`
- A host C toolchain (including a C compiler, linker, and archiver) for the mruby build

Check the tools with:

```sh
zig version
ruby --version
rake --version
cc --version
```

## Build and run example

```sh
zig build
zig build run
```

To run the example that only needs the minimal mruby configuration:

```sh
zig build run -Dexample=arithmetic -Dfeature-option=minimal
```

The minimal configuration includes the compiler but no IO gem, so this
example evaluates Ruby code and prints the result from Zig.

## Usage

Add this project as a dependency:

```sh
zig fetch --save=mruby_zig 'git+https://github.com/kunix-cc/mruby-zig.git#master'
```

Then, add the following to your `build.zig`:

```zig
// Define the dependency
const mruby = b.dependency("mruby_zig", .{
    .target = target,
    .optimize = optimize,
});

// Add the import
mod.root_module.addImport("mruby_zig", mruby.module("mruby_zig"));
```

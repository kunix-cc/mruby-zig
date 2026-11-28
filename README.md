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


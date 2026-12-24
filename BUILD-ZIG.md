# Native Zig build

Requires Zig 0.17.1 and the host Vulkan loader development package. Run from this repository.

```sh
zig build --release=fast -j4
```

Zig compiles the layer and VulkanSafeStruct C++ directly and installs the library and loader manifest under zig-out. The two exact Khronos revisions are fetched using build.zig.zon and checked against their content hashes. No Git submodules, CMake or Ninja are used in this build. Keep the downloaded zig-pkg contents for offline builds. The manifest resolves the library relative to its installation directory.

The source uses an ordinary loop to initialize even-numbered query indices because the bundled libc++ lacks views::stride. This preserves the set of query indices. The library uses Zig's C++ runtime, so this route still needs rendering and latency regression testing. Validation on Linux x86-64 included a release build, cached rebuild, shared-library loading and Vulkan device enumeration with LOW_LATENCY_LAYER=1. The loader emits the existing layer API 1.3 versus application API 1.4 warning. The SDK-built layer remains the installed game runtime.

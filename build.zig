const std = @import("std");
pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{ .preferred_optimize_mode = .ReleaseFast });
    const headers = b.dependency("vulkan_headers", .{});
    const utility = b.dependency("vulkan_utility", .{});
    const module = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .link_libcpp = true,
        .pic = true,
    });
    module.addIncludePath(headers.path("Vulkan-Headers-36872f9062b17b1a30b8ed1d81ca5ea6bb608a72/include"));
    module.addIncludePath(utility.path("Vulkan-Utility-Libraries-b538fb5b08513aa78346cd414ad5e576a2a3e920/include"));
    module.addIncludePath(b.path("src"));
    module.addCSourceFiles(.{ .files = &.{
        "src/context.cc",
        "src/delay_controller.cc",
        "src/device_clock.cc",
        "src/device_context.cc",
        "src/helper.cc",
        "src/instance_context.cc",
        "src/layer.cc",
        "src/layer_context.cc",
        "src/physical_device_context.cc",
        "src/queue_context.cc",
        "src/strategies/anti_lag/device_strategy.cc",
        "src/strategies/anti_lag/queue_strategy.cc",
        "src/strategies/device_strategy.cc",
        "src/strategies/low_latency2/device_strategy.cc",
        "src/strategies/low_latency2/queue_strategy.cc",
        "src/strategies/low_latency2/semaphore_signal.cc",
        "src/strategies/low_latency2/swapchain_monitor.cc",
        "src/strategies/queue_strategy.cc",
        "src/submission_span.cc",
        "src/timestamp_pool.cc",
    }, .flags = &.{ "-std=c++23", "-D_GLIBCXX_ASSERTIONS", "-D__STDC_CONSTANT_MACROS", "-D__STDC_FORMAT_MACROS", "-D__STDC_LIMIT_MACROS" } });
    module.addCSourceFiles(.{ .root = utility.path("Vulkan-Utility-Libraries-b538fb5b08513aa78346cd414ad5e576a2a3e920/src/vulkan"), .files = &.{
        "vk_safe_struct_core.cpp", "vk_safe_struct_ext.cpp", "vk_safe_struct_khr.cpp", "vk_safe_struct_utils.cpp", "vk_safe_struct_vendor.cpp", "vk_safe_struct_manual.cpp",
    }, .flags = &.{"-std=c++17"} });
    module.linkSystemLibrary("vulkan", .{});
    const lib = b.addLibrary(.{ .name = "VkLayer_KORTHOS_LowLatency", .linkage = .dynamic, .root_module = module });
    b.installArtifact(lib);
    // The loader resolves this path relative to the installed manifest.
    const manifest = b.addWriteFiles();
    const raw = @embedFile("low_latency_layer.json.in");
    const json = std.mem.replaceOwned(u8, b.allocator, raw, "libVkLayer_KORTHOS_LowLatency.so", "../../../lib/libVkLayer_KORTHOS_LowLatency.so") catch @panic("OOM");
    b.getInstallStep().dependOn(&b.addInstallFile(manifest.add("low_latency_layer.json", json), "share/vulkan/implicit_layer.d/low_latency_layer.json").step);
}

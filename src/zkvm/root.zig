//! zkVM Core module
//! 
//! This module provides the core zkVM implementation, including:
//! - VM architecture and instruction set
//! - VM execution engine
//! - Trace generation for proving

const std = @import("std");
const field = @import("field");
const crypto = @import("crypto");
const air = @import("air");

// Export VM implementation
pub const vm = @import("vm.zig");

// Re-export for convenience
pub const VM = vm.VM;
pub const VMState = vm.VMState;
pub const Instruction = vm.Instruction;
pub const Opcode = vm.Opcode;
pub const ExecutionTrace = vm.ExecutionTrace;
pub const TraceStep = vm.TraceStep;

test "zkvm module loads" {
    // Placeholder test
    try std.testing.expect(true);
}

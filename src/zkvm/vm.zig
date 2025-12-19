//! zkVM Core Implementation
//! 
//! This module provides the core virtual machine for zero-knowledge proofs.
//! Inspired by Cairo paper and leanMultisig's VM design.

const std = @import("std");
const field = @import("field");
const crypto = @import("crypto");
const air = @import("air");

const FieldElement = field.FieldElement;
const Allocator = std.mem.Allocator;

/// VM instruction opcodes
pub const Opcode = enum(u8) {
    // Arithmetic operations
    add = 0x01,
    sub = 0x02,
    mul = 0x03,
    div = 0x04,
    
    // Memory operations
    load = 0x10,
    store = 0x11,
    load_immediate = 0x12,
    
    // Control flow
    jump = 0x20,
    jump_if_zero = 0x21,
    jump_if_not_zero = 0x22,
    call = 0x23,
    ret = 0x24,
    
    // Stack operations
    push = 0x30,
    pop = 0x31,
    dup = 0x32,
    swap = 0x33,
    
    // Halt
    halt = 0xFF,
};

/// VM instruction
pub const Instruction = struct {
    opcode: Opcode,
    operand1: ?FieldElement = null,
    operand2: ?FieldElement = null,
    operand3: ?FieldElement = null,
};

/// VM state
pub const VMState = struct {
    // Registers
    pc: usize = 0, // Program counter
    sp: usize = 0, // Stack pointer
    fp: usize = 0, // Frame pointer
    
    // Memory
    memory: []FieldElement,
    memory_size: usize,
    
    // Stack
    stack: []FieldElement,
    stack_size: usize,
    stack_capacity: usize,
    
    allocator: Allocator,
    
    const Self = @This();
    
    pub fn init(memory_size: usize, stack_capacity: usize, allocator: Allocator) !Self {
        const memory = try allocator.alloc(FieldElement, memory_size);
        errdefer allocator.free(memory);
        
        const stack = try allocator.alloc(FieldElement, stack_capacity);
        errdefer allocator.free(stack);
        
        // Initialize memory to zero
        for (0..memory_size) |i| {
            memory[i] = FieldElement.fromU64(0);
        }
        
        return Self{
            .memory = memory,
            .memory_size = memory_size,
            .stack = stack,
            .stack_size = 0,
            .stack_capacity = stack_capacity,
            .allocator = allocator,
        };
    }
    
    pub fn deinit(self: *Self) void {
        self.allocator.free(self.memory);
        self.allocator.free(self.stack);
    }
    
    /// Push value onto stack
    pub fn push(self: *Self, value: FieldElement) !void {
        if (self.stack_size >= self.stack_capacity) {
            return error.StackOverflow;
        }
        self.stack[self.stack_size] = value;
        self.stack_size += 1;
    }
    
    /// Pop value from stack
    pub fn pop(self: *Self) !FieldElement {
        if (self.stack_size == 0) {
            return error.StackUnderflow;
        }
        self.stack_size -= 1;
        return self.stack[self.stack_size];
    }
    
    /// Load from memory
    pub fn load(self: *Self, address: usize) !FieldElement {
        if (address >= self.memory_size) {
            return error.InvalidAddress;
        }
        return self.memory[address];
    }
    
    /// Store to memory
    pub fn store(self: *Self, address: usize, value: FieldElement) !void {
        if (address >= self.memory_size) {
            return error.InvalidAddress;
        }
        self.memory[address] = value;
    }
};

/// Execution trace for proving
pub const ExecutionTrace = struct {
    steps: std.ArrayList(TraceStep),
    allocator: Allocator,
    
    const Self = @This();
    
    pub fn init(allocator: Allocator) Self {
        return Self{
            .steps = std.ArrayList(TraceStep).init(allocator),
            .allocator = allocator,
        };
    }
    
    pub fn addStep(self: *Self, step: TraceStep) !void {
        try self.steps.append(step);
    }
    
    pub fn deinit(self: *Self) void {
        self.steps.deinit();
    }
};

/// Single trace step
pub const TraceStep = struct {
    pc: usize,
    instruction: Instruction,
    stack_state: []FieldElement,
    memory_state: []FieldElement,
    allocator: Allocator,
    
    pub fn deinit(self: *TraceStep) void {
        self.allocator.free(self.stack_state);
        self.allocator.free(self.memory_state);
    }
};

/// Virtual Machine
pub const VM = struct {
    state: VMState,
    program: []const Instruction,
    trace: ExecutionTrace,
    allocator: Allocator,
    
    const Self = @This();
    
    pub fn init(program: []const Instruction, memory_size: usize, stack_capacity: usize, allocator: Allocator) !Self {
        const state = try VMState.init(memory_size, stack_capacity, allocator);
        errdefer state.deinit();
        
        const trace = ExecutionTrace.init(allocator);
        errdefer trace.deinit();
        
        return Self{
            .state = state,
            .program = program,
            .trace = trace,
            .allocator = allocator,
        };
    }
    
    pub fn deinit(self: *Self) void {
        // Clean up trace steps
        for (self.trace.steps.items) |*step| {
            step.deinit();
        }
        self.trace.deinit();
        self.state.deinit();
    }
    
    /// Execute a single instruction
    pub fn executeInstruction(self: *Self) !bool {
        if (self.state.pc >= self.program.len) {
            return false; // Program ended
        }
        
        const instruction = self.program[self.state.pc];
        
        // Record trace step
        const stack_copy = try self.allocator.alloc(FieldElement, self.state.stack_size);
        errdefer self.allocator.free(stack_copy);
        @memcpy(stack_copy, self.state.stack[0..self.state.stack_size]);
        
        const memory_copy = try self.allocator.alloc(FieldElement, self.state.memory_size);
        errdefer self.allocator.free(memory_copy);
        @memcpy(memory_copy, self.state.memory);
        
        const trace_step = TraceStep{
            .pc = self.state.pc,
            .instruction = instruction,
            .stack_state = stack_copy,
            .memory_state = memory_copy,
            .allocator = self.allocator,
        };
        try self.trace.addStep(trace_step);
        
        // Execute instruction
        switch (instruction.opcode) {
            .add => {
                const b = try self.state.pop();
                const a = try self.state.pop();
                const result = a.add(b);
                try self.state.push(result);
            },
            .sub => {
                const b = try self.state.pop();
                const a = try self.state.pop();
                const result = a.sub(b);
                try self.state.push(result);
            },
            .mul => {
                const b = try self.state.pop();
                const a = try self.state.pop();
                const result = a.mul(b);
                try self.state.push(result);
            },
            .div => {
                const b = try self.state.pop();
                const a = try self.state.pop();
                const result = a.div(b) orelse return error.DivisionByZero;
                try self.state.push(result);
            },
            .load_immediate => {
                if (instruction.operand1) |value| {
                    try self.state.push(value);
                } else {
                    return error.InvalidInstruction;
                }
            },
            .load => {
                if (instruction.operand1) |addr_val| {
                    const addr = @as(usize, @intCast(addr_val.toU64()));
                    const value = try self.state.load(addr);
                    try self.state.push(value);
                } else {
                    return error.InvalidInstruction;
                }
            },
            .store => {
                if (instruction.operand1) |addr_val| {
                    const addr = @as(usize, @intCast(addr_val.toU64()));
                    const value = try self.state.pop();
                    try self.state.store(addr, value);
                } else {
                    return error.InvalidInstruction;
                }
            },
            .jump => {
                if (instruction.operand1) |target_val| {
                    self.state.pc = @as(usize, @intCast(target_val.toU64()));
                    return true; // Continue execution
                } else {
                    return error.InvalidInstruction;
                }
            },
            .jump_if_zero => {
                const condition = try self.state.pop();
                if (condition.isZero()) {
                    if (instruction.operand1) |target_val| {
                        self.state.pc = @as(usize, @intCast(target_val.toU64()));
                        return true;
                    }
                }
            },
            .halt => {
                return false; // Stop execution
            },
            else => {
                return error.UnsupportedInstruction;
            },
        }
        
        self.state.pc += 1;
        return true; // Continue execution
    }
    
    /// Run the VM until halt
    pub fn run(self: *Self) !void {
        while (try self.executeInstruction()) {
            // Continue execution
        }
    }
    
    /// Get execution trace
    pub fn getTrace(self: *const Self) *const ExecutionTrace {
        return &self.trace;
    }
};

test "vm basic arithmetic" {
    const allocator = std.testing.allocator;
    
    // Program: push 5, push 3, add, halt
    const program = [_]Instruction{
        Instruction{ .opcode = .load_immediate, .operand1 = FieldElement.fromU64(5) },
        Instruction{ .opcode = .load_immediate, .operand1 = FieldElement.fromU64(3) },
        Instruction{ .opcode = .add },
        Instruction{ .opcode = .halt },
    };
    
    var vm = try VM.init(&program, 1024, 1024, allocator);
    defer vm.deinit();
    
    try vm.run();
    
    // Check result on stack
    const result = try vm.state.pop();
    try std.testing.expectEqual(@as(u64, 8), result.toU64());
}

test "vm memory operations" {
    const allocator = std.testing.allocator;
    
    // Program: push 42, store at 0, load from 0, halt
    const program = [_]Instruction{
        Instruction{ .opcode = .load_immediate, .operand1 = FieldElement.fromU64(42) },
        Instruction{ .opcode = .store, .operand1 = FieldElement.fromU64(0) },
        Instruction{ .opcode = .load, .operand1 = FieldElement.fromU64(0) },
        Instruction{ .opcode = .halt },
    };
    
    var vm = try VM.init(&program, 1024, 1024, allocator);
    defer vm.deinit();
    
    try vm.run();
    
    // Check value was stored and loaded
    const value = try vm.state.pop();
    try std.testing.expectEqual(@as(u64, 42), value.toU64());
    
    // Check memory
    const mem_value = try vm.state.load(0);
    try std.testing.expectEqual(@as(u64, 42), mem_value.toU64());
}


// Simple 1-core CPU (8-bit, 8 registers, small instruction memory)
module CPU(
    input clk,
    input rst,
    output [7:0] out
);

    // --- Program Counter ---
    reg [7:0] pc;
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 0;
        else
            pc <= pc + 1;
    end

    // --- Instruction Memory (16 instructions max) ---
    reg [15:0] instr_mem [0:15]; // 8-bit opcode + 8-bit operand
    initial begin
        // Example program: add 5 + 3 and store in R0
        // opcode 0 = load immediate, 1 = add
        instr_mem[0] = 16'b00000001_00000101; // load R0, 5
        instr_mem[1] = 16'b00000010_00000011; // load R1, 3
        instr_mem[2] = 16'b00000011_00000000; // add R0 + R1 -> R2
        instr_mem[3] = 16'b00000000_00000000; // nop / end
    end

    wire [7:0] opcode = instr_mem[pc][15:8];
    wire [7:0] operand = instr_mem[pc][7:0];

    // --- Registers ---
    reg [7:0] regs [0:7];
    
    // --- ALU ---
    reg [7:0] alu_out;
    always @(*) begin
        case(opcode)
            8'd0: alu_out = 0;
            8'd1: alu_out = operand;                  // load immediate
            8'd2: alu_out = regs[1];                  // load R1
            8'd3: alu_out = regs[0] + regs[1];       // add R0 + R1
            default: alu_out = 0;
        endcase
    end

    // --- Write back to registers ---
    always @(posedge clk) begin
        if (rst) begin
            regs[0] <= 0;
            regs[1] <= 0;
            regs[2] <= 0;
        end else begin
            case(opcode)
                8'd1: regs[0] <= alu_out;   // load R0
                8'd2: regs[1] <= alu_out;   // load R1
                8'd3: regs[2] <= alu_out;   // store add result in R2
            endcase
        end
    end

    assign out = regs[2]; // output result of addition

endmodule

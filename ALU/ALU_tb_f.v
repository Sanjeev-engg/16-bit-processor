
module ALU_tb_final;

    reg [15:0] A, B;
    reg [3:0] alu_control;
    reg carry_in;

    wire [31:0] alu_result;
    wire carry_out, borrow_out;
    wire [15:0] remainder;
    wire zero_flag, negative_flag, overflow_flag;

    integer total, passed, failed;

    ALU DUT (
        .A(A),
        .B(B),
        .alu_control(alu_control),
        .carry_in(carry_in),
        .alu_result(alu_result),
        .carry_out(carry_out),
        .borrow_out(borrow_out),
        .remainder(remainder),
        .zero_flag(zero_flag),
        .negative_flag(negative_flag),
        .overflow_flag(overflow_flag)
    );

    task check;
        input [15:0] in_A, in_B;
        input [3:0] operation;
        input in_carry;
        input [31:0] exp_result;
        input exp_carry, exp_borrow;
        input [15:0] exp_remainder;
        input exp_overflow;

        reg exp_zero, exp_negative;

        begin
            A = in_A;
            B = in_B;
            alu_control = operation;
            carry_in = in_carry;

            exp_zero = (exp_result == 0);
            exp_negative = exp_result[15];

            #10;

            total = total + 1;

            if (alu_result === exp_result &&
                carry_out === exp_carry &&
                borrow_out === exp_borrow &&
                remainder === exp_remainder &&
                overflow_flag === exp_overflow &&
                zero_flag === exp_zero &&
                negative_flag === exp_negative) begin

                passed = passed + 1;
                $display("PASS | OP=%b A=%h B=%h RESULT=%h",
                         operation, in_A, in_B, alu_result);
            end
            else begin
                failed = failed + 1;
                $display("FAIL | OP=%b A=%h B=%h", operation, in_A, in_B);
                $display("Expected Result=%h Actual Result=%h",
                         exp_result, alu_result);
                $display("Expected C/B/R/O=%b %b %h %b",
                         exp_carry, exp_borrow, exp_remainder, exp_overflow);
                $display("Actual   C/B/R/O=%b %b %h %b",
                         carry_out, borrow_out, remainder, overflow_flag);
            end
        end
    endtask

    initial begin
        total = 0;
        passed = 0;
        failed = 0;

        $dumpfile("ALU_final.vcd");
        $dumpvars(0, ALU_tb_final);

        $display("\n================================");
        $display("     FINAL ALU VERIFICATION");
        $display("================================\n");

        // ADD
        check(16'd100, 16'd20, 4'b0000, 0, 32'd120, 0, 0, 0, 0);
        check(16'hFFFF, 16'd1, 4'b0000, 0, 32'h00010000, 1, 0, 0, 0);
        check(16'h7FFF, 16'd1, 4'b0000, 0, 32'h00008000, 0, 0, 0, 1);

        // ADDC
        check(16'd100, 16'd20, 4'b0001, 1, 32'd121, 0, 0, 0, 0);
        check(16'hFFFF, 16'd0, 4'b0001, 1, 32'h00010000, 1, 0, 0, 0);
        check(16'h7FFF, 16'd0, 4'b0001, 1, 32'h00008000, 0, 0, 0, 1);

        // SUB
        check(16'd100, 16'd20, 4'b0010, 0, 32'd80, 0, 0, 0, 0);
        check(16'd0, 16'd1, 4'b0010, 0, 32'h0000FFFF, 0, 1, 0, 0);
        check(16'h8000, 16'd1, 4'b0010, 0, 32'h00007FFF, 0, 0, 0, 1);
        check(16'h7FFF, 16'hFFFF, 4'b0010, 0, 32'h00008000, 0, 1, 0, 1);

        // MUL
        check(16'd0, 16'hFFFF, 4'b0011, 0, 32'd0, 0, 0, 0, 0);
        check(16'd1, 16'hFFFF, 4'b0011, 0, 32'h0000FFFF, 0, 0, 0, 0);
        check(16'hFFFF, 16'hFFFF, 4'b0011, 0, 32'hFFFE0001, 0, 0, 0, 0);

        // DIV
        check(16'd25, 16'd4, 4'b0101, 0, 32'd6, 0, 0, 16'd1, 0);
        check(16'd0, 16'd7, 4'b0101, 0, 32'd0, 0, 16'd0, 0,0);
        check(16'hFFFF, 16'd256, 4'b0101, 0, 32'd255, 0, 0, 16'd255, 0);
        check(16'd100, 16'd0, 4'b0101, 0, 32'd0, 0, 16'd0, 0,0);

        // AND, OR, XOR, NOT
        check(16'hAAAA, 16'h5555, 4'b0110, 0, 32'd0, 0, 0, 0, 0);
        check(16'hAAAA, 16'h5555, 4'b0111, 0, 32'h0000FFFF, 0, 0, 0, 0);
        check(16'hAAAA, 16'hFFFF, 4'b1000, 0, 32'h00005555, 0, 0, 0, 0);
        check(16'h00FF, 16'd0, 4'b1001, 0, 32'h0000FF00, 0, 0, 0, 0);

        // SLT and SLTU
        check(16'hFFFF, 16'd1, 4'b1010, 0, 32'd1, 0, 0, 0, 0);
        check(16'h7FFF, 16'h8000, 4'b1010, 0, 32'd0, 0, 0, 0, 0);
        check(16'hFFFF, 16'd1, 4'b1011, 0, 32'd0, 0, 0, 0, 0);
        check(16'd1, 16'hFFFF, 4'b1011, 0, 32'd1, 0, 0, 0, 0);

        // SLL and SRL
        check(16'd1, 16'd0, 4'b0100, 0, 32'd1, 0, 0, 0, 0);
        check(16'd1, 16'd15, 4'b0100, 0, 32'h00008000, 0, 0, 0, 0);
        check(16'hFFFF, 16'd15, 4'b1100, 0, 32'd1, 0, 0, 0, 0);

        // SRA
        check(16'h8000, 16'd15, 4'b1101, 0, 32'hFFFFFFFF, 0, 0, 0, 0);
        check(16'h7FFF, 16'd15, 4'b1101, 0, 32'd0, 0, 0, 0, 0);

        // ROL
        check(16'h8000, 16'd1, 4'b1110, 0, 32'd1, 0, 0, 0, 0);
        check(16'd1, 16'd15, 4'b1110, 0, 32'h00008000, 0, 0, 0, 0);
        check(16'h1234, 16'd0, 4'b1110, 0, 32'h00001234, 0, 0, 0, 0);

        // ROR
        check(16'h0001, 16'd1, 4'b1111, 0, 32'h00008000, 0, 0, 0, 0);
        check(16'h8000, 16'd15, 4'b1111, 0, 32'd1, 0, 0, 0, 0);
        check(16'h1234, 16'd0, 4'b1111, 0, 32'h00001234, 0, 0, 0, 0);

        $display("\n================================");
        $display("       FINAL TEST SUMMARY");
        $display("================================");
        $display("Total Tests : %0d", total);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        $display("================================\n");

        if (failed == 0)
            $display("ALL FINAL TESTS PASSED!");
        else
            $display("FINAL VERIFICATION FAILED!");

        $finish;
    end

endmodule

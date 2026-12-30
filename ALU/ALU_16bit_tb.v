`timescale 1ns/1ps

module ALU_16bit_tb;

    reg [15:0] A, B;
    reg [3:0] alu_control;
    reg carry_in;

    wire [31:0] alu_result;
    wire carry_out, borrow_out;
    wire [15:0] remainder;
    wire zero_flag, negative_flag, overflow_flag;

    integer passed = 0;
    integer failed = 0;

    // DUT Instantiation
    ALU uut (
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

    // Test task
    task check_result;
        input [3:0] op;
        input [15:0] a, b;
        input cin;
        input [31:0] expected_result;
        input [15:0] expected_remainder;
        input expected_carry;
        input expected_borrow;
        input expected_overflow;

        begin
            A = a;
            B = b;
            alu_control = op;
            carry_in = cin;

            #10;

            if (alu_result === expected_result &&
                remainder === expected_remainder &&
                carry_out === expected_carry &&
                borrow_out === expected_borrow &&
                overflow_flag === expected_overflow &&
                zero_flag === (expected_result == 0) &&
                negative_flag === expected_result[15]) begin

                $display("PASS | OP=%b | A=%h | B=%h | RESULT=%h",
                         op, a, b, alu_result);

                passed = passed + 1;
            end
            else begin

                $display("FAIL | OP=%b | A=%h | B=%h", op, a, b);
                $display("Expected Result=%h | Actual Result=%h",
                         expected_result, alu_result);

                $display("Expected Carry=%b | Actual Carry=%b",
                         expected_carry, carry_out);

                $display("Expected Borrow=%b | Actual Borrow=%b",
                         expected_borrow, borrow_out);

                $display("Expected Overflow=%b | Actual Overflow=%b",
                         expected_overflow, overflow_flag);

                $display("Expected Remainder=%h | Actual Remainder=%h",
                         expected_remainder, remainder);

                failed = failed + 1;
            end
        end
    endtask


    initial begin

        $display("\n========== ALU TESTBENCH STARTED ==========\n");


        // ADD
        $display("\n--- ADD ---");

        check_result(4'b0000, 16'd100, 16'd20, 0,
                     32'd120, 0, 0, 0, 0);

        check_result(4'b0000, 16'hFFFF, 16'd1, 0,
                     32'h10000, 0, 1, 0, 0);

        check_result(4'b0000, 16'h7FFF, 16'd1, 0,
                     32'h08000, 0, 0, 0, 1);


        // ADDC
        $display("\n--- ADDC ---");

        check_result(4'b0001, 16'd100, 16'd20, 1,
                     32'd121, 0, 0, 0, 0);

        check_result(4'b0001, 16'hFFFF, 16'd0, 1,
                     32'h10000, 0, 1, 0, 0);

        check_result(4'b0001, 16'h7FFF, 16'd0, 1,
                     32'h08000, 0, 0, 0, 1);


        // SUB
        $display("\n--- SUB ---");

        check_result(4'b0010, 16'd100, 16'd20, 0,
                     32'd80, 0, 0, 0, 0);

        check_result(4'b0010, 16'd20, 16'd100, 0,
                     32'd65456, 0, 0, 1, 0);

        check_result(4'b0010, 16'h8000, 16'd1, 0,
                     32'h00007FFF, 0, 0, 0, 1);


        // MUL
        $display("\n--- MUL ---");

        check_result(4'b0011, 16'd100, 16'd20, 0,
                     32'd2000, 0, 0, 0, 0);

        check_result(4'b0011, 16'd255, 16'd255, 0,
                     32'd65025, 0, 0, 0, 0);

        check_result(4'b0011, 16'hFFFF, 16'd2, 0,
                     32'd131070, 0, 0, 0, 0);


        // DIV
        $display("\n--- DIV ---");

        check_result(4'b0101, 16'd25, 16'd4, 0,
                     32'd6, 16'd1, 0, 0, 0);

        check_result(4'b0101, 16'd100, 16'd20, 0,
                     32'd5, 16'd0, 0, 0, 0);

        check_result(4'b0101, 16'd7, 16'd2, 0,
                     32'd3, 16'd1, 0, 0, 0);

        check_result(4'b0101, 16'd100, 16'd0, 0,
                     32'd0, 16'd0, 0, 0, 0);


        // AND
        $display("\n--- AND ---");

        check_result(4'b0110, 16'hAAAA, 16'h0F0F, 0,
                     32'h00000A0A, 0, 0, 0, 0);


        // OR
        $display("\n--- OR ---");

        check_result(4'b0111, 16'hAAAA, 16'h0F0F, 0,
                     32'h0000AFAF, 0, 0, 0, 0);


        // XOR
        $display("\n--- XOR ---");

        check_result(4'b1000, 16'hAAAA, 16'h0F0F, 0,
                     32'h0000A5A5, 0, 0, 0, 0);


        // NOT
        $display("\n--- NOT ---");

        check_result(4'b1001, 16'h00FF, 16'd0, 0,
                     32'h0000FF00, 0, 0, 0, 0);


        // SLT - Signed
        $display("\n--- SLT ---");

        check_result(4'b1010, 16'hFFFF, 16'd1, 0,
                     32'd1, 0, 0, 0, 0);

        check_result(4'b1010, 16'd10, 16'd20, 0,
                     32'd1, 0, 0, 0, 0);

        check_result(4'b1010, 16'd20, 16'd10, 0,
                     32'd0, 0, 0, 0, 0);


        // SLTU - Unsigned
        $display("\n--- SLTU ---");

        check_result(4'b1011, 16'hFFFF, 16'd1, 0,
                     32'd0, 0, 0, 0, 0);

        check_result(4'b1011, 16'd1, 16'hFFFF, 0,
                     32'd1, 0, 0, 0, 0);


        // SLL
        $display("\n--- SLL ---");

        check_result(4'b0100, 16'h0003, 16'd2, 0,
                     32'd12, 0, 0, 0, 0);

        check_result(4'b0100, 16'h8000, 16'd1, 0,
                     32'd0, 0, 0, 0, 0);


        // SRL
        $display("\n--- SRL ---");

        check_result(4'b1100, 16'h8000, 16'd1, 0,
                     32'h00004000, 0, 0, 0, 0);


        // SRA
        $display("\n--- SRA ---");

        check_result(4'b1101, 16'hFFF8, 16'd2, 0,
                     32'hFFFFFFFE, 0, 0, 0, 0);

        check_result(4'b1101, 16'h0008, 16'd2, 0,
                     32'h00000002, 0, 0, 0, 0);


        // ROL
        $display("\n--- ROL ---");

        check_result(4'b1110, 16'h8001, 16'd1, 0,
                     32'h00000003, 0, 0, 0, 0);

        check_result(4'b1110, 16'h1234, 16'd0, 0,
                     32'h00001234, 0, 0, 0, 0);


        // ROR
        $display("\n--- ROR ---");

        check_result(4'b1111, 16'h8001, 16'd1, 0,
                     32'h0000C000, 0, 0, 0, 0);

        check_result(4'b1111, 16'h1234, 16'd0, 0,
                     32'h00001234, 0, 0, 0, 0);


        // Final summary
        $display("\n========== TEST SUMMARY ==========");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);

        if (failed == 0)
            $display("\nALL TESTS PASSED!");
        else
            $display("\nSOME TESTS FAILED!");

        $display("==================================\n");

        $finish;

    end

endmodule

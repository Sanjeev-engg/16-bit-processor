
`timescale 1ns/1ps

module ALU_tb_s2;

    reg [15:0] A, B;
    reg [3:0] alu_control;
    reg carry_in;

    wire [31:0] alu_result;
    wire carry_out, borrow_out;
    wire [15:0] remainder;
    wire zero_flag, negative_flag, overflow_flag;

    integer pass_count = 0;
    integer fail_count = 0;

    // ALU instantiation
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

    // Test verification task
    task check_result;

        input [15:0] test_A;
        input [15:0] test_B;
        input [3:0] test_control;
        input [31:0] expected_result;
        input expected_carry;
        input expected_borrow;
        input [15:0] expected_remainder;
        input expected_overflow;

        reg expected_zero;
        reg expected_negative;

        begin

            A = test_A;
            B = test_B;
            alu_control = test_control;

            expected_zero = (expected_result == 32'b0);
            expected_negative = expected_result[15];

            #10;

            if (
                alu_result === expected_result &&
                carry_out === expected_carry &&
                borrow_out === expected_borrow &&
                remainder === expected_remainder &&
                overflow_flag === expected_overflow &&
                zero_flag === expected_zero &&
                negative_flag === expected_negative
            ) begin

                $display("PASS | A=%0d B=%0d Control=%b Result=%0d Remainder=%0d",
                         A, B, alu_control, alu_result, remainder);

                pass_count = pass_count + 1;

            end
            else begin

                $display("FAIL | A=%0d B=%0d Control=%b", A, B, alu_control);

                $display("Expected Result=%0d Carry=%b Borrow=%b Rem=%0d Overflow=%b",
                         expected_result, expected_carry, expected_borrow,
                         expected_remainder, expected_overflow);

                $display("Actual   Result=%0d Carry=%b Borrow=%b Rem=%0d Overflow=%b",
                         alu_result, carry_out, borrow_out,
                         remainder, overflow_flag);

                fail_count = fail_count + 1;

            end

        end

    endtask


    // Stage 2 - Boundary Value Testing
    initial begin

        A = 0;
        B = 0;
        alu_control = 0;
        carry_in = 0;

        // 1. ADD: Maximum + Maximum
        carry_in = 0;
        check_result(16'd65535, 16'd65535, 4'b0000,
                     32'd131070, 1'b1, 1'b0, 16'd0, 1'b0);

        // 2. ADDC: Maximum + Maximum + Carry
        carry_in = 1;
        check_result(16'd65535, 16'd65535, 4'b0001,
                     32'd131071, 1'b1, 1'b0, 16'd0, 1'b0);

        // 3. SUB: Zero - One
        carry_in = 0;
        check_result(16'd0, 16'd1, 4'b0010,
                     32'd65535, 1'b0, 1'b1, 16'd0, 1'b0);

        // 4. MUL: Maximum * Maximum
        check_result(16'd65535, 16'd65535, 4'b0011,
                     32'd4294836225, 1'b0, 1'b0, 16'd0, 1'b0);

        // 5. DIV: Maximum / One
        check_result(16'd65535, 16'd1, 4'b0101,
                     32'd65535, 1'b0, 1'b0, 16'd0, 1'b0);

        // 6. DIV: Maximum / Maximum
        check_result(16'd65535, 16'd65535, 4'b0101,
                     32'd1, 1'b0, 1'b0, 16'd0, 1'b0);

        // 7. DIV: Maximum / 256
        check_result(16'd65535, 16'd256, 4'b0101,
                     32'd255, 1'b0, 1'b0, 16'd255, 1'b0);

        // 8. SLL: Shift left by 15
        check_result(16'd1, 16'd15, 4'b0100,
                     32'd32768, 1'b0, 1'b0, 16'd0, 1'b0);

        // 9. SRL: Shift right by 15
        check_result(16'd65535, 16'd15, 4'b1100,
                     32'd1, 1'b0, 1'b0, 16'd0, 1'b0);

        // 10. SRA: Arithmetic shift of -8 by 15
        check_result(16'd65528, 16'd15, 4'b1101,
                     32'hFFFFFFFF, 1'b0, 1'b0, 16'd0, 1'b0);

        // 11. ROL: Rotate left by 15
             check_result(16'd32768, 16'd15, 4'b1110,
             32'd16384, 1'b0, 1'b0, 16'd0, 1'b0);

        // 12. ROR: Rotate right by 15
        check_result(16'd1, 16'd15, 4'b1111,
                     32'd2, 1'b0, 1'b0, 16'd0, 1'b0);

        
    // STAGE 2 - PART B: SIGNED ARITHMETIC TESTING

        // 1. ADD: -10 + 20
    check_result(16'hFFF6, 16'd20, 4'b0000,
             32'd65546, 1'b1, 1'b0, 16'd0, 1'b0);

    // 2. ADD: -10 + -20
    check_result(16'hFFF6, 16'hFFEC, 4'b0000,
             32'd131042, 1'b1, 1'b0, 16'd0, 1'b0);

    // 3. ADD: -32768 + -1
    check_result(16'h8000, 16'hFFFF, 4'b0000,
             32'd98303, 1'b1, 1'b0, 16'd0, 1'b1);

    // 4. SUB: -10 - 20 = -30
    check_result(16'hFFF6, 16'd20, 4'b0010,
                 32'd65506, 1'b0, 1'b0, 16'd0, 1'b0);

     // 5. SUB: 10 - (-20)
     check_result(16'd10, 16'hFFEC, 4'b0010,
             32'd30, 1'b0, 1'b1, 16'd0, 1'b0);
    // 6. SUB: -32768 - 1 = overflow
    check_result(16'h8000, 16'd1, 4'b0010,
                 32'd32767, 1'b0, 1'b0, 16'd0, 1'b1);

    // 7. SLT: -10 < 20 = TRUE
    check_result(16'hFFF6, 16'd20, 4'b1010,
                 32'd1, 1'b0, 1'b0, 16'd0, 1'b0);

    // 8. SLT: 20 < -10 = FALSE
    check_result(16'd20, 16'hFFF6, 4'b1010,
                 32'd0, 1'b0, 1'b0, 16'd0, 1'b0);

    // 9. SLT: -10 < -20 = FALSE
    check_result(16'hFFF6, 16'hFFEC, 4'b1010,
                 32'd0, 1'b0, 1'b0, 16'd0, 1'b0);

    // 10. SLTU: 65535 < 1 = FALSE
    check_result(16'hFFFF, 16'd1, 4'b1011,
                 32'd0, 1'b0, 1'b0, 16'd0, 1'b0);



        // Final summary
        $display("--------------------------------------");
        $display("STAGE 2 - BOUNDARY TEST SUMMARY");
        $display("--------------------------------------");
        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------------");

        $finish;

    end

endmodule

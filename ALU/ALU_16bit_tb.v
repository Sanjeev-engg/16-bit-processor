`timescale 1ns/1ps

module ALU_tb;

    reg [15:0] A, B;
    reg [3:0] alu_control;
    reg carry_in;

    wire [31:0] alu_result;
    wire carry_out, borrow_out;
    wire [15:0] remainder;
    wire zero_flag, negative_flag, overflow_flag;

    integer pass_count = 0;
    integer fail_count = 0;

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

    task check_result;
        input [31:0] expected_result;
        input expected_carry;
        input expected_borrow;
        input [15:0] expected_remainder;
        input expected_overflow;

        begin
            #10;

            if (
                alu_result === expected_result &&
                carry_out === expected_carry &&
                borrow_out === expected_borrow &&
                remainder === expected_remainder &&
                overflow_flag === expected_overflow &&
                zero_flag === (expected_result == 0) &&
                negative_flag === expected_result[15]
            ) begin
                $display("PASS | A=%0d B=%0d Control=%b Result=%0d Remainder=%0d",
                          A, B, alu_control, alu_result, remainder);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL | A=%0d B=%0d Control=%b",
                         A, B, alu_control);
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

    initial begin

        // ADD
        $display("    ADD  \n                        ");
        alu_control = 4'b0000; carry_in = 0;
        A = 16'd100; B = 16'd20;
        check_result(32'd120, 0, 0, 0, 0);

        A = 16'd65535; B = 16'd1;
        check_result(32'd65536, 1, 0, 0, 0);

        A = 16'd32767; B = 16'd1;
        check_result(32'd32768, 0, 0, 0, 1);

        // ADDC
         $display("          \n    ADDC   \n                       ");
        alu_control = 4'b0001; carry_in = 1;
        A = 16'd100; B = 16'd20;
        check_result(32'd121, 0, 0, 0, 0);

        A = 16'd65535; B = 16'd0;
        check_result(32'd65536, 1, 0, 0, 0);

        A = 16'd32767; B = 16'd0;
        check_result(32'd32768, 0, 0, 0, 1);

        // SUB
         $display("          \n    SUBB   \n                       ");
        alu_control = 4'b0010; carry_in = 0;
        A = 16'd100; B = 16'd20;
        check_result(32'd80, 0, 0, 0, 0);

        A = 16'd20; B = 16'd100;
        check_result(32'd65456, 0, 1, 0, 0);

        A = 16'd32768; B = 16'd1;
        check_result(32'd32767, 0, 0, 0, 1);

        // MUL
         $display("          \n    MUL   \n                       ");
        alu_control = 4'b0011;
        A = 16'd100; B = 16'd20;
        check_result(32'd2000, 0, 0, 0, 0);

        A = 16'd255; B = 16'd255;
        check_result(32'd65025, 0, 0, 0, 0);

        A = 16'd65535; B = 16'd2;
        check_result(32'd131070, 0, 0, 0, 0);

        // DIV
         $display("          \n    DIV   \n                       ");
        alu_control = 4'b0101;
        A = 16'd25; B = 16'd4;
        check_result(32'd6, 0, 0, 16'd1, 0);

        A = 16'd100; B = 16'd20;
        check_result(32'd5, 0, 0, 16'd0, 0);

        A = 16'd7; B = 16'd2;
        check_result(32'd3, 0, 0, 16'd1, 0);

        A = 16'd100; B = 16'd0;
        check_result(32'd0, 0, 0, 16'd0, 0);

        // AND
         $display("          \n    AND   \n                       ");
        alu_control = 4'b0110;
        A = 16'd43690; B = 16'd3855;
        check_result(32'd2570, 0, 0, 0, 0);

        // OR
         $display("          \n    OR   \n                       ");
        alu_control = 4'b0111;
        A = 16'd43690; B = 16'd3855;
        check_result(32'd44975, 0, 0, 0, 0);

        // XOR
         $display("          \n    XOR   \n                       ");
        alu_control = 4'b1000;
        A = 16'd43690; B = 16'd3855;
        check_result(32'd42405, 0, 0, 0, 0);

        // NOT
         $display("          \n    NOT   \n                       ");
        alu_control = 4'b1001;
        A = 16'd255; B = 16'd0;
        check_result(32'd65280, 0, 0, 0, 0);

        // SLT (Signed)
         $display("          \n    SLT(SIGN)   \n                       ");
        alu_control = 4'b1010;
        A = 16'd65535; B = 16'd1;
        check_result(32'd1, 0, 0, 0, 0);

        A = 16'd10; B = 16'd20;
        check_result(32'd1, 0, 0, 0, 0);

        A = 16'd20; B = 16'd10;
        check_result(32'd0, 0, 0, 0, 0);

        // SLTU (Unsigned)
         $display("          \n    SLT(UNSIGN)   \n                       ");
        alu_control = 4'b1011;
        A = 16'd65535; B = 16'd1;
        check_result(32'd0, 0, 0, 0, 0);

        A = 16'd1; B = 16'd65535;
        check_result(32'd1, 0, 0, 0, 0);

        // SLL
         $display("          \n    SLL   \n                       ");
        alu_control = 4'b0100;
        A = 16'd3; B = 16'd2;
        check_result(32'd12, 0, 0, 0, 0);

        A = 16'd32768; B = 16'd1;
        check_result(32'd0, 0, 0, 0, 0);

        // SRL
         $display("          \n    SRL   \n                       ");
        alu_control = 4'b1100;
        A = 16'd32768; B = 16'd1;
        check_result(32'd16384, 0, 0, 0, 0);

        // SRA
         $display("          \n    SRA   \n                       ");
        alu_control = 4'b1101;
        A = 16'd65528; B = 16'd2;
        check_result(32'd4294967294, 0, 0, 0, 0);

        A = 16'd8; B = 16'd2;
        check_result(32'd2, 0, 0, 0, 0);

        // ROL
         $display("          \n    ROL   \n                       ");
        alu_control = 4'b1110;
        A = 16'd32769; B = 16'd1;
        check_result(32'd3, 0, 0, 0, 0);

        A = 16'd4660; B = 16'd0;
        check_result(32'd4660, 0, 0, 0, 0);

        // ROR
         $display("          \n    ROR   \n                       ");
        alu_control = 4'b1111;
        A = 16'd32769; B = 16'd1;
         check_result(32'd49152, 0, 0, 0, 0);

        A = 16'd4660; B = 16'd0;
        check_result(32'd4660, 0, 0, 0, 0);

        // SUMMARY
        $display("--------------------------------------");
        $display("          TEST SUMMARY");
        $display("--------------------------------------");
        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------------");

        $finish;
    end

endmodule
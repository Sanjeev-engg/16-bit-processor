
`timescale 1ns/1ps

module ALU_tb_s3;

    reg [15:0] A, B;
    reg [3:0] alu_control;
    reg carry_in;

    wire [31:0] alu_result;
    wire carry_out, borrow_out;
    wire [15:0] remainder;
    wire zero_flag, negative_flag, overflow_flag;

    integer i;
    integer pass_count = 0;
    integer fail_count = 0;
    integer op_count [0:15];
    integer j;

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

    // Reference model variables
    reg [31:0] expected_result;
    reg [15:0] expected_remainder;
    reg expected_carry;
    reg expected_borrow;
    reg expected_overflow;
    reg expected_zero;
    reg expected_negative;
    reg [15:0] rotate_temp;
    reg [16:0] temp;


    // Independent Reference Model
    task calculate_expected;

        input [15:0] test_A;
        input [15:0] test_B;
        input [3:0] test_control;
        input test_carry_in;

        begin

            // Default values
            expected_result = 32'b0;
            expected_remainder = 16'b0;
            expected_carry = 1'b0;
            expected_borrow = 1'b0;
            expected_overflow = 1'b0;
            temp = 17'b0;
            rotate_temp = 16'b0;

            case (test_control)

                // ADD
                4'b0000: begin
                    temp = {1'b0,test_A} + {1'b0,test_B};
                    expected_result = {15'b0,temp};
                    expected_carry = temp[16];
                    expected_overflow =
                        (~(test_A[15]^test_B[15])) &
                        (temp[15]^test_A[15]);
                end

                // ADDC
                4'b0001: begin
                    temp = {1'b0,test_A} + {1'b0,test_B}
                           + test_carry_in;
                    expected_result = {15'b0,temp};
                    expected_carry = temp[16];
                    expected_overflow =
                        (~(test_A[15]^test_B[15])) &
                        (temp[15]^test_A[15]);
                end

                // SUB
                4'b0010: begin
                    temp = {1'b0,test_A} - {1'b0,test_B};
                    expected_result = {16'b0,temp[15:0]};
                    expected_borrow = (test_A < test_B);
                    expected_overflow =
                        (test_A[15]^test_B[15]) &
                        (temp[15]^test_A[15]);
                end

                // MUL
                4'b0011: begin
                    expected_result = test_A * test_B;
                end

                // SLL
                4'b0100: begin
                    expected_result =
                        {16'b0,(test_A << test_B[3:0])};
                end

                // DIV
                4'b0101: begin
                    if (test_B != 0) begin
                        expected_result = test_A / test_B;
                        expected_remainder = test_A % test_B;
                    end
                end

                // AND
                4'b0110:
                    expected_result = {16'b0,(test_A & test_B)};

                // OR
                4'b0111:
                    expected_result = {16'b0,(test_A | test_B)};

                // XOR
                4'b1000:
                    expected_result = {16'b0,(test_A ^ test_B)};

                // NOT
                4'b1001:
                    expected_result = {16'b0,(~test_A)};

                // SLT - Signed comparison
                4'b1010:
                    expected_result =
                        ($signed(test_A) < $signed(test_B)) ? 32'd1 : 32'd0;

                // SLTU - Unsigned comparison
                4'b1011:
                    expected_result =
                        (test_A < test_B) ? 32'd1 : 32'd0;

                // SRL
                4'b1100:
                    expected_result =
                        {16'b0,(test_A >> test_B[3:0])};

                // SRA
                4'b1101:
                    expected_result =
                        {{16{test_A[15]}},
                         ($signed(test_A) >>> test_B[3:0])};

                // ROL
                4'b1110: begin
                    if (test_B[3:0] == 0)
                        rotate_temp = test_A;
                    else
                        rotate_temp =
                            (test_A << test_B[3:0]) |
                            (test_A >> (16-test_B[3:0]));

                    expected_result = {16'b0,rotate_temp};
                end

                // ROR
                4'b1111: begin
                    if (test_B[3:0] == 0)
                        rotate_temp = test_A;
                    else
                        rotate_temp =
                            (test_A >> test_B[3:0]) |
                            (test_A << (16-test_B[3:0]));

                    expected_result = {16'b0,rotate_temp};
                end

            endcase

            // Calculate flags
            expected_zero = (expected_result == 32'b0);
            expected_negative = expected_result[15];

        end

    endtask


   
    initial begin

        A = 0;
        B = 0;
        alu_control = 0;
        carry_in = 0;

        // Initialize operation counters
     for (j = 0; j < 16; j = j + 1) begin
      op_count[j] = 0;
    end

        $display("====================================");
        $display("STAGE 3 - RANDOMIZED VERIFICATION");
        $display("====================================");

        // Generate 1000 random test cases
        for (i = 0; i < 10000; i = i + 1) begin

            // Generate random inputs
            A = $random;
            B = $random;
            alu_control = $random;
            carry_in = $random;

            // Count operation coverage
          op_count[alu_control] = op_count[alu_control] + 1;

            // Calculate expected outputs
            calculate_expected(A, B, alu_control, carry_in);

            // Allow ALU outputs to settle
            #10;

            // Compare expected and actual outputs
            if (
                alu_result === expected_result &&
                carry_out === expected_carry &&
                borrow_out === expected_borrow &&
                remainder === expected_remainder &&
                overflow_flag === expected_overflow &&
                zero_flag === expected_zero &&
                negative_flag === expected_negative
            ) begin

                pass_count = pass_count + 1;

            end
            else begin

                fail_count = fail_count + 1;

                $display("--------------------------------");
                $display("FAIL at Test Number: %0d", i + 1);
                $display("A=%0d B=%0d Control=%b Carry_in=%b",
                         A, B, alu_control, carry_in);

                $display("Expected Result=%0d Carry=%b Borrow=%b",
                         expected_result, expected_carry, expected_borrow);

                $display("Actual Result=%0d Carry=%b Borrow=%b",
                         alu_result, carry_out, borrow_out);

                $display("Expected Remainder=%0d Overflow=%b Zero=%b Negative=%b",
                         expected_remainder, expected_overflow,
                         expected_zero, expected_negative);

                $display("Actual Remainder=%0d Overflow=%b Zero=%b Negative=%b",
                         remainder, overflow_flag,
                         zero_flag, negative_flag);

                $display("--------------------------------");

            end

        end

        // Final summary
        $display("");
        $display("====================================");
        $display("STAGE 3 - RANDOMIZED TEST SUMMARY");
        $display("====================================");
        $display("Total Tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("====================================");
        

        
        // Operation Coverage Report
        $display("");
        $display("======================================");
        $display("       ALU OPERATION COVERAGE");
        $display("======================================");

        $display("ADD  (0000): %0d", op_count[0]);
        $display("ADDC (0001): %0d", op_count[1]);
        $display("SUB  (0010): %0d", op_count[2]);
        $display("MUL  (0011): %0d", op_count[3]);
        $display("SLL  (0100): %0d", op_count[4]);
        $display("DIV  (0101): %0d", op_count[5]);
        $display("AND  (0110): %0d", op_count[6]);
        $display("OR   (0111): %0d", op_count[7]);
        $display("XOR  (1000): %0d", op_count[8]);
        $display("NOT  (1001): %0d", op_count[9]);
        $display("SLT  (1010): %0d", op_count[10]);
        $display("SLTU (1011): %0d", op_count[11]);
        $display("SRL  (1100): %0d", op_count[12]);
        $display("SRA  (1101): %0d", op_count[13]);
        $display("ROL  (1110): %0d", op_count[14]);
        $display("ROR  (1111): %0d", op_count[15]);

        $display("======================================");


        $finish;

    end


endmodule

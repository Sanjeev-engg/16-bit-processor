
module ALU (
    input  [15:0] A,
    input  [15:0] B,
    input  [3:0]  alu_control,
    input         carry_in,

    output reg [31:0] alu_result,
    output reg        carry_out,
    output reg        borrow_out,
    output reg [15:0] remainder,
    output reg        zero_flag,
    output reg        negative_flag,
    output reg        overflow_flag
);

    reg [16:0] temp;

    always @(*) begin

        // Default values
        alu_result    = 32'b0;
        carry_out     = 1'b0;
        borrow_out    = 1'b0;
        remainder     = 1'b0;
        zero_flag     = 1'b0;
        negative_flag = 1'b0;
        overflow_flag = 1'b0;
        temp          = 17'b0;

        case (alu_control)

            // 0000 - ADD
            4'b0000: begin
                temp = {1'b0, A} + {1'b0, B};

                alu_result = {15'b0, temp};
                carry_out = temp[16];

                overflow_flag =
                    (~(A[15] ^ B[15])) & (temp[15] ^ A[15]);
            end
            
            // 0001 - ADDC
            4'b0001: begin 
                temp = {1'b0, A} + {1'b0, B} + carry_in;

              alu_result = {15'b0, temp};
              carry_out = temp[16];

              overflow_flag =
                  (~(A[15] ^ B[15])) & (temp[15] ^ A[15]);
            end

            //0010 - SUB
            4'b0010: begin 
                temp = {1'b0, A} - {1'b0, B};

             alu_result = {16'b0, temp[15:0]};
             borrow_out = (A < B);

             overflow_flag =
                (A[15] ^ B[15]) & (temp[15] ^ A[15]);
            end
            
            //0011 - MUL
            4'b0011: begin 
              alu_result = {16'b0, A} * {16'b0, B};
            end
            
            //0101 - DIV 
            4'b0101: begin
             if (B != 16'b0) begin
              alu_result = A / B;  // Quotient
              remainder  = A % B;  // Remainder
             end
            else begin
             alu_result = 32'b0;
             remainder  = 16'b0;
            end
            end

            //0110 - AND
            4'b0110: begin
             alu_result = A & B;
            end

            // 0111 - OR
            4'b0111: begin
             alu_result = A | B;
            end

             // 1000 - XOR
             4'b1000: begin
              alu_result = A ^ B;
            end

             // 1001 - NOT
             4'b1001: begin
             alu_result = {16'b0, (~A)};
            end

             // 1010 - SLT (Signed)
             4'b1010: begin
             alu_result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            end

           // 1011 - SLTU (Unsigned)
             4'b1011: begin
             alu_result = (A < B) ? 32'd1 : 32'd0;
            end

            // 0100 - SLL (Shift Left Logical)
            4'b0100: begin
             alu_result = {16'b0, (A << B[3:0])};
            end

            // 1100 - SRL (Shift Right Logical)
            4'b1100: begin
             alu_result = {16'b0, (A >> B[3:0])};
            end

           // 1101 - SRA (Shift Right Arithmetic)
           4'b1101: begin
            alu_result = {{16{A[15]}}, ($signed(A) >>> B[3:0])};
            end

           // 1110 - ROL (Rotate Left)
         4'b1110: begin
          if (B[3:0] == 0)
            alu_result = {16'b0, A};
          else
        alu_result = {16'b0, ((A << B[3:0]) | (A >> (16 - B[3:0])))};
        end

            // 1111 - ROR (Rotate Right)
         4'b1111: begin
           if (B[3:0] == 0)
            alu_result = {16'b0, A};
          else
            alu_result = {16'b0, ((A >> B[3:0]) | (A << (16 - B[3:0])))};
        end


            default:
                alu_result = 32'b0;

        endcase

        // Status flags
        zero_flag     = (alu_result == 32'b0);
        negative_flag = alu_result[15];

    end

endmodule
//Enabled register module
//implements a Register of parameterized and reset type (Async or Sync) width when REG_EN == 1
module enabled_FF #(parameter WIDTH = 18, parameter REG_EN = 1'b1, parameter RSTTYPE = "SYNC") 
(
    input clk,
    input rst,
    input ce,
    input  [WIDTH-1:0] in,
    output [WIDTH-1:0] out
);  
    generate
        if (REG_EN) begin
            reg [WIDTH-1:0] in_reg;
            assign out = in_reg;
            if (RSTTYPE == "SYNC") begin
                always @(posedge clk) begin
                    if (rst) 
                        in_reg <= 'b0;
                    else if (ce)
                        in_reg <= in;     
                end
            end
            else if (RSTTYPE == "ASYNC" ) begin
                always @(posedge clk or posedge rst) begin
                    if (rst) 
                        in_reg <= 'b0;
                    else if (ce)
                        in_reg <= in;     
                end
            end
        end
        else
            assign out = in; 
    endgenerate  
endmodule
module DSP48A1 #(
    parameter  A0REG       = 1'b0,
    parameter  A1REG       = 1'b1,
    parameter  B0REG       = 1'b0,
    parameter  B1REG       = 1'b1,
    parameter  CREG        = 1'b1,
    parameter  DREG        = 1'b1,
    parameter  MREG        = 1'b1,
    parameter  PREG        = 1'b1,
    parameter  CARRYINREG  = 1'b1,
    parameter  CARRYOUTREG = 1'b1,
    parameter  OPMODEREG   = 1'b1,
    parameter  CARRYINSEL  = "OPMODE5",  // "OPMODE5" | "CARRYIN"
    parameter  B_INPUT     = "DIRECT",   // "DIRECT"  | "CASCADE"
    parameter  RSTTYPE     = "SYNC"      // "SYNC"    | "ASYNC"
)(
    // -- Clock
    input         CLK,
    // -- Data inputs
    input  [17:0] A,
    input  [17:0] B,
    input  [17:0] D,
    input  [47:0] C,
    input         CARRYIN,
    // -- Control 
    input  [7:0]  OPMODE,
    // -- Clock enables
    input         CEA,
    input         CEB,
    input         CEC,
    input         CED,
    input         CEM,
    input         CEP,
    input         CECARRYIN,
    input         CEOPMODE,
    // -- Resets (active high, sync or async per RSTTYPE)
    input         RSTA,
    input         RSTB,
    input         RSTC,
    input         RSTD,
    input         RSTM,
    input         RSTP,
    input         RSTCARRYIN,
    input         RSTOPMODE,
    // -- Cascade inputs
    input  [17:0] BCIN,
    input  [47:0] PCIN,
    // -- Data outputs
    output [47:0] P,
    output [35:0] M,
    output        CARRYOUT,
    output        CARRYOUTF,
    // -- Cascade outputs
    output [17:0] BCOUT,
    output [47:0] PCOUT
);  
    //Enabled FF for OPMODE 
    wire [7:0] OPMODE_out;
    enabled_FF #(.WIDTH(8), .REG_EN(OPMODEREG), .RSTTYPE(RSTTYPE)) OPMODE_REG 
    (
        .clk(CLK),      
        .rst(RSTOPMODE),      
        .ce(CEOPMODE),        
        .in(OPMODE),
        .out(OPMODE_out)
    );

    //Generate cascaded or direct mode B_input 
    wire [17:0] B_input;
    generate
        if (B_INPUT == "DIRECT")
            assign B_input = B;
        else if (B_INPUT == "CASCADE")
            assign B_input = BCIN;
        else 
            assign B_input = 'b0;
    endgenerate

    //Input Data Enabled FFs
    wire [17:0]A0_out;
    wire [17:0]B0_out;
    wire [47:0]C_out;
    wire [17:0]D_out;
    enabled_FF #(.WIDTH(18), .REG_EN(A0REG), .RSTTYPE(RSTTYPE)) A0_REG 
    (
        .clk(CLK),      
        .rst(RSTA),      
        .ce(CEA),        
        .in(A),
        .out(A0_out)
    );
    enabled_FF #(.WIDTH(18), .REG_EN(B0REG), .RSTTYPE(RSTTYPE)) B0_REG 
    (
        .clk(CLK),      
        .rst(RSTB),      
        .ce(CEB),        
        .in(B_input),
        .out(B0_out)
    );
    enabled_FF #(.WIDTH(48), .REG_EN(CREG), .RSTTYPE(RSTTYPE)) C_REG 
    (
        .clk(CLK),      
        .rst(RSTC),      
        .ce(CEC),        
        .in(C),
        .out(C_out)
    );
    enabled_FF #(.WIDTH(18), .REG_EN(DREG), .RSTTYPE(RSTTYPE)) D_REG 
    (
        .clk(CLK),      
        .rst(RSTD),      
        .ce(CED),        
        .in(D),
        .out(D_out)
    );

    wire [17:0] B_D; //Pre-Adder/Subtractor D + B | D - B
    wire [17:0] B_mux; 
    assign B_D = (OPMODE_out[6])? (D_out - B0_out):(D_out + B0_out);
    assign B_mux = (OPMODE_out[4])? B_D:B0_out;  //Choose Pre-Adder signal or Direct B input 

    //Second A and B Enabled Registers, (could be Pre-Added D + B or D - B and B input could be direct or cascaded)  
    wire [17:0]A1_out;
    wire [17:0]B1_out;
    assign BCOUT = B1_out;
    enabled_FF #(.WIDTH(18), .REG_EN(A1REG), .RSTTYPE(RSTTYPE)) A1_REG 
    (
        .clk(CLK),      
        .rst(RSTA),      
        .ce(CEA),        
        .in(A0_out),
        .out(A1_out)
    );
    enabled_FF #(.WIDTH(18), .REG_EN(B1REG), .RSTTYPE(RSTTYPE)) B1_REG 
    (
        .clk(CLK),      
        .rst(RSTB),      
        .ce(CEB),        
        .in(B_mux),
        .out(B1_out)
    );
    //Multiply A1 Reg output to B1 
    wire [35:0] M_wire;
    assign M_wire = A1_out * B1_out;
    enabled_FF #(.WIDTH(36), .REG_EN(MREG), .RSTTYPE(RSTTYPE)) M_REG 
    (
        .clk(CLK),      
        .rst(RSTM),      
        .ce(CEM),        
        .in(M_wire),
        .out(M)
    );
    //Enable/Disable Carry in 
    wire CARRYIN_mux, CYI_out;
    generate
        if (CARRYINSEL == "OPMODE5")
            assign CARRYIN_mux = OPMODE_out[5];
        else if (CARRYINSEL == "CARRYIN")
            assign CARRYIN_mux = CARRYIN;
        else 
            assign CARRYIN_mux = 'b0;
    endgenerate
    enabled_FF #(.WIDTH(1), .REG_EN(CARRYINREG), .RSTTYPE(RSTTYPE)) CYI  //Carry in enabled register 
    (
        .clk(CLK),      
        .rst(RSTCARRYIN),      
        .ce(CECARRYIN),        
        .in(CARRYIN_mux),
        .out(CYI_out)
    );
    //Implement X and Z MUXs 
    reg [47:0] X_mux_out, Z_mux_out;
    always @(*) begin
        case (OPMODE_out[1:0])
            2'd0: X_mux_out = 48'b0;
            2'd1: X_mux_out = {{12{M[35]}},M};
            2'd2: X_mux_out = P;
            2'd3: X_mux_out = {D_out[11:0], A1_out, B1_out};
        endcase
    end
    always @(*) begin
        case (OPMODE_out[3:2])
            2'd0: Z_mux_out = 48'b0;
            2'd1: Z_mux_out = PCIN;
            2'd2: Z_mux_out = P;
            2'd3: Z_mux_out = C_out;
        endcase
    end

    wire [48:0] post_add;
    wire CARRYOUT_input;    
    //Post-Addition process and Carryoutto enabled registers
    assign post_add = (OPMODE_out[7])? 
    (Z_mux_out - (X_mux_out + CYI_out)):
    (Z_mux_out + (X_mux_out + CYI_out)); 
    assign CARRYOUT_input = post_add[48];
    enabled_FF #(.WIDTH(48), .REG_EN(PREG), .RSTTYPE(RSTTYPE)) P_REG 
    (
        .clk(CLK),      
        .rst(RSTP),      
        .ce(CEP),        
        .in(post_add[47:0]),
        .out(P)
    );
    enabled_FF #(.WIDTH(1), .REG_EN(CARRYOUTREG), .RSTTYPE(RSTTYPE)) CYO 
    (
        .clk(CLK),      
        .rst(RSTCARRYIN),      
        .ce(CECARRYIN),        
        .in(CARRYOUT_input),
        .out(CARRYOUT)
    );

    assign CARRYOUTF = CARRYOUT;
    assign PCOUT = P;
endmodule
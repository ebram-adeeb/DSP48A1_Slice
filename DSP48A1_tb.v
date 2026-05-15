module DSP48A1_tb ();
    reg CLK;
    reg [17:0] A;
    reg [17:0] B;
    reg [17:0] D;
    reg [47:0] C;
    reg CARRYIN;
    reg [7:0]  OPMODE;
    reg CEA, CEB, CEC, CED, CEM, CEP, CECARRYIN, CEOPMODE;
    reg RSTA, RSTB, RSTC, RSTD, RSTM, RSTP, RSTCARRYIN, RSTOPMODE;
    reg [17:0] BCIN;
    reg [47:0] PCIN;
    wire [47:0] P;
    wire [35:0] M;
    wire CARRYOUT, CARRYOUTF;
    wire [17:0] BCOUT;
    wire [47:0] PCOUT;

    //ports for the expected output
    reg [47:0] P_expected;
    reg [35:0] M_expected;
    reg CARRYOUT_expected, CARRYOUTF_expected;
    reg [17:0] BCOUT_expected;
    reg [47:0] PCOUT_expected;

    //uut instantiation
    DSP48A1 #(
        .A0REG(0), .A1REG(1), .B0REG(0), .B1REG(1),
        .CREG(1), .DREG(1), .MREG(1), .PREG(1),
        .CARRYINREG(1), .CARRYOUTREG(1), .OPMODEREG(1),
        .CARRYINSEL("OPMODE5"), .B_INPUT("DIRECT"), .RSTTYPE("SYNC")
    ) uut (
        .CLK(CLK), .A(A), .B(B), .C(C), .D(D), 
        .CARRYIN(CARRYIN), .OPMODE(OPMODE),
        .CEA(CEA), .CEB(CEB), .CEC(CEC), .CED(CED), 
        .CEM(CEM), .CEP(CEP), .CECARRYIN(CECARRYIN), 
        .CEOPMODE(CEOPMODE), .RSTA(RSTA), .RSTB(RSTB),
        .RSTC(RSTC), .RSTD(RSTD), .RSTM(RSTM), .RSTP(RSTP), 
        .RSTCARRYIN(RSTCARRYIN), .RSTOPMODE(RSTOPMODE), 
        .BCIN(BCIN), .PCIN(PCIN), .P(P), .M(M), 
        .CARRYOUT(CARRYOUT), .CARRYOUTF(CARRYOUTF), 
        .BCOUT(BCOUT), .PCOUT(PCOUT)
    );

    //clock generation
    initial begin
        CLK = 0;
        forever
            #5 CLK = ~CLK;
    end

    initial begin
        //2.1. Verify Reset Operation
        RSTA = 1; RSTB = 1; RSTC = 1; RSTD = 1;
        RSTM = 1; RSTP = 1; RSTCARRYIN = 1; RSTOPMODE = 1;
        P_expected = 0; M_expected = 0;
        CARRYOUT_expected = 0; CARRYOUTF_expected = 0;
        BCOUT_expected = 0; PCOUT_expected = 0;
        A = $random; B = $random; C = $random; D = $random; 
        CARRYIN = $random; OPMODE = $random;
        BCIN = $random; PCIN = $random;
        CEA = $random; CEB = $random; CEC = $random; CED = $random; 
        CEM = $random; CEP = $random; 
        CECARRYIN = $random; CEOPMODE = $random;
        @(negedge CLK);
        @(negedge CLK);
        if (P !== P_expected ||  M !== M_expected 
            || CARRYOUT !== CARRYOUT_expected || CARRYOUTF !== CARRYOUTF_expected 
            || BCOUT !== BCOUT_expected || PCOUT !== PCOUT_expected) begin
            $display("Error!");
            $stop;
        end
        //Deassert all reset signals and assert all clock enable signals
        RSTA = 0; RSTB = 0; RSTC = 0; RSTD = 0;
        RSTM = 0; RSTP = 0; RSTCARRYIN = 0; RSTOPMODE = 0;
        CEA = 1; CEB = 1; CEC = 1; CED = 1; CEM = 1; CEP = 1; CECARRYIN = 1; CEOPMODE = 1;
        //2.2. Verify DSP Path 1
        OPMODE = 8'b11011101;
        A = 20; B = 10; C = 350; D = 25;
        CARRYIN = $random; BCIN = $random; PCIN = $random;
        P_expected = 'h32; M_expected = 'h12c;
        CARRYOUT_expected = 0; CARRYOUTF_expected = 0;
        BCOUT_expected = 'hf; 
        @(negedge CLK);
        @(negedge CLK);
        @(negedge CLK);
        @(negedge CLK);
        if (P !== P_expected ||  M !== M_expected 
            || CARRYOUT !== CARRYOUT_expected || CARRYOUTF !== CARRYOUTF_expected 
            || BCOUT !== BCOUT_expected || PCOUT !== P_expected) begin
            $display("Error!");
            $stop;
        end
        //2.3. Verify DSP Path 2
        OPMODE = 8'b00010000;
        A = 20; B = 10; C = 350; D = 25;
        CARRYIN = $random; BCIN = $random; PCIN = $random;
        P_expected = 0; M_expected = 'h2bc;
        CARRYOUT_expected = 0; CARRYOUTF_expected = 0;
        BCOUT_expected = 'h23; 
        @(negedge CLK);
        @(negedge CLK);
        @(negedge CLK);
        if (P !== P_expected ||  M !== M_expected 
            || CARRYOUT !== CARRYOUT_expected || CARRYOUTF !== CARRYOUTF_expected 
            || BCOUT !== BCOUT_expected || PCOUT !== P_expected) begin
            $display("Error!");
            $stop;
        end
        //2.4. Verify DSP Path 3
        OPMODE = 8'b00001010;
        A = 20; B = 10; C = 350; D = 25;
        CARRYIN = $random; BCIN = $random; PCIN = $random;
        P_expected = P; M_expected = 'hc8;
        CARRYOUT_expected = CARRYOUT; CARRYOUTF_expected = CARRYOUTF;
        BCOUT_expected = 'ha; 
        @(negedge CLK);
        @(negedge CLK);
        @(negedge CLK);
        if (P !== P_expected ||  M !== M_expected 
            || CARRYOUT !== CARRYOUT_expected || CARRYOUTF !== CARRYOUTF_expected 
            || BCOUT !== BCOUT_expected || PCOUT !== P_expected) begin
            $display("Error!");
            $stop;
        end
        //2.5. Verify DSP Path 4
        OPMODE = 8'b10100111;
        A = 5; B = 6; C = 350; D = 25; PCIN = 3000;
        CARRYIN = $random; BCIN = $random;
        P_expected = 'hfe6fffec0bb1; M_expected = 'h1e;
        CARRYOUT_expected = 1; CARRYOUTF_expected = 1;
        BCOUT_expected = 'h6; 
        @(negedge CLK);
        @(negedge CLK);
        @(negedge CLK);
        if (P !== P_expected ||  M !== M_expected 
            || CARRYOUT !== CARRYOUT_expected || CARRYOUTF !== CARRYOUTF_expected 
            || BCOUT !== BCOUT_expected || PCOUT !== P_expected) begin
            $display("Error!");
            $stop;
        end
        $stop;
    end

    //monitor
    initial begin
    $monitor("t=%0t | OPMODE=%b | A=%d B=%d D=%d C=%d | BCOUT=%h M=%h P=%h CARRYOUT=%b CARRYOUTF=%b",
              $time, OPMODE, A, B, D, C, BCOUT, M, P, CARRYOUT, CARRYOUTF);
    end
endmodule
`timescale 1ns / 1ps

module RegFileTestbench();

    parameter Halfcycle = 5; //half period is 5ns

    localparam Cycle = 2*Halfcycle;

    reg Clock;
    reg rst;

    // Clock Signal generation:
    initial Clock = 0; 
    always #(Halfcycle) Clock = ~Clock;

    // Wires to test the ALU
    // These are read from the input vector
    reg [31:0] RegWriteData;
    reg [4:0] RegWriteIndex, RegReadIndex1, RegReadIndex2;
    reg RegWEn;
    reg [31:0] REFout1;
    reg [31:0] REFout2; 

    wire [31:0] DUTout1;
    wire [31:0] DUTout2;

    // Task for checking output
    task checkOutput;

        if ( REFout1 !== DUTout1 ) begin
            $display("FAIL: REG OUTPUT1 ERROR");
            $display("\tDUTout: 0x%h, REFout: 0x%h", DUTout1, REFout1);
        $finish();
        end else if ( REFout2 != DUTout2 ) begin
            $display("FAIL: REG OUTPUT2 ERROR");
            $display("\tDUTout: 0x%h, REFout: 0x%h", DUTout2, REFout2);
        $finish();
        end
        else begin
            $display("PASS: REGPASS");
            //$display("\tDUTout: 0x%h, REFout: 0x%h", A, B, DUTout, REFout);
        end
    endtask


    // This is where the modules being tested are instantiated. 

    RegFile DUT( 
        .clk(Clock),
        .rst(rst),
        .RegWEn(RegWEn),
        .RegWriteIndex(RegWriteIndex),
        .RegReadIndex1(RegReadIndex1),
        .RegReadIndex2(RegReadIndex2),
        .RegWriteData(RegWriteData),
        .RegReadData1(DUTout1),
        .RegReadData2(DUTout2));

    /////////////////////////////////////////////////////////////////
    // Change this number to reflect the number of testcases in your
    // testvector input file, which you can find with the command:
    // % wc -l ../sim/tests/testvectors.input
    // //////////////////////////////////////////////////////////////
    localparam testcases = 80;

    reg [111:0] testvector [0:testcases-1]; // Each testcase has 115 bits:

    // RegWD = random.randint(0, 0xffffffff)
    // RegWI = random.randint(0, 0x1f)
    // RegRI1 = random.randint(0, 0x1f)
    // RegRI2 = random.randint(0, 0x1f)
    // RegWE = random.randint(0, 0x1)
    // REFout1 = RegFileArray[RegRI1]
    // REFout2 = RegFileArray[RegRI2]

    integer i; // integer used for looping in non-generate statement

    initial begin
        #0;
        $vcdpluson;

        rst = 1;
        repeat (3) @(posedge Clock);
        @(negedge Clock);
        rst = 0;

        $readmemb("../../tests/testvectors.input", testvector);
        for (i = 0; i < testcases; i = i + 1) begin
            // TODO
            #1;
            RegWriteData = testvector[i][111:80];
            RegWriteIndex = testvector[i][79:75];
            RegReadIndex1 = testvector[i][74:70];
            RegReadIndex2 = testvector[i][69:65];
            RegWEn = testvector[i][64];
            REFout1 = testvector[i][63:32];
            REFout2 = testvector[i][31:0];
            #1;
            @(posedge Clock);
            // remember that the ReadData is only available in the next clock cycle!
            checkOutput();
        end
        $display("\n\nALL TESTS PASSED!");
        $vcdplusoff;
        $finish();
    end

endmodule

//  Module: ALUTestVectorTestbench
//  Desc:   Alternative 32-bit ALU testbench for the RISC-V Processor
//  Feel free to edit this testbench to add additional functionality
//  
//  Note that this testbench only tests correct operation of the ALU,
//  it doesn't check that you're mux-ing the correct values into the inputs
//  of the ALU. 

`timescale 1ns / 1ps

module PartialLoadVectorTestbench();

    parameter Halfcycle = 5; //half period is 5ns

    localparam Cycle = 2*Halfcycle;

    reg Clock;

    // Clock Signal generation:
    initial Clock = 0; 
    always #(Halfcycle) Clock = ~Clock;

    // Wires to test the ALU
    // These are read from the input vector
    reg [2:0] funct;
    reg [1:0] bottom_two;
    reg [31:0] data_from_mem;
    reg [31:0] REFout; 
    wire [31:0] DUTout;

    // Task for checking output
    task checkOutput;
        input [2:0] funct;
        input [1:0] bottom_two;
        input [31:0] data_from_mem;
        if ( REFout !== DUTout ) begin
            $display("FAIL: Incorrect result for funct: %b, addr: %b", funct, bottom_two);
            $display("\tData: 0x%h, DUTout: 0x%h, REFout: 0x%h", data_from_mem, DUTout, REFout);
        $finish();
        end
        else begin
            $display("PASS: funct: %b, addr: %b", funct, bottom_two);
            $display("\tData: 0x%h, DUTout: 0x%h, REFout: 0x%h", data_from_mem, DUTout, REFout);
        end
    endtask


    // This is where the modules being tested are instantiated. 
    PartialLoad DUT(
        .funct(funct),
        .bottom_two(bottom_two),
        .data_from_mem(data_from_mem),
        .data_to_reg(DUTout));


    /////////////////////////////////////////////////////////////////
    // Change this number to reflect the number of testcases in your
    // testvector input file, which you can find with the command:
    // % wc -l ../sim/tests/testvectors.input
    // //////////////////////////////////////////////////////////////
    localparam testcases = 75;

    reg [68:0] testvector [0:testcases-1]; // Each testcase has 68 bits:
    // 3 for funct 3, 2 for bottom two bits of mem addr, 32 for data from mem, and 32 for output
    integer i; // integer used for looping in non-generate statement

    initial 
    begin
        $vcdpluson;
        $readmemb("../../tests/partialloadtestv.input", testvector);
        for (i = 0; i < testcases; i = i + 1) 
        begin
            // TODO
            #1;
            funct = testvector[i][68:66];
            bottom_two = testvector[i][65:64];
            data_from_mem = testvector[i][63:32];
            REFout = testvector[i][31:0];
            #2;
            checkOutput(funct, bottom_two, data_from_mem);
        end
        $display("\n\nALL TESTS PASSED!");
        $vcdplusoff;
        $finish();
    end

endmodule

//  Module: ALUTestVectorTestbench
//  Desc:   Alternative 32-bit ALU testbench for the RISC-V Processor
//  Feel free to edit this testbench to add additional functionality
//  
//  Note that this testbench only tests correct operation of the ALU,
//  it doesn't check that you're mux-ing the correct values into the inputs
//  of the ALU. 

`timescale 1ns / 1ps

module PartialStoreVectorTestbench();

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
    reg [31:0] data_from_reg;
    reg we;
    reg [31:0] REFout_data; 
    reg [3:0] REFout_mask;
    wire [31:0] DUTout_data;
    wire [3:0] DUTout_mask;
    // Task for checking output
    task checkOutput;
        input [2:0] funct;
        input [1:0] bottom_two;
        input [31:0] data_from_reg;
        input we;
        if ( (REFout_data !== DUTout_data) || (REFout_mask != DUTout_mask) ) begin
            $display("FAIL: Incorrect result for funct: %b, addr: %b, we: %b", funct, bottom_two, we);
            $display("\tData: 0x%h, DUTout_data: 0x%h, REFout_data: 0x%h, DUTout_mask: %b, REFout_mask: %b", data_from_reg, DUTout_data, REFout_data, DUTout_mask, REFout_mask);
        $finish();
        end
        else begin
            $display("PASS: funct: %b, addr: %b, we: %b", funct, bottom_two, we);
            $display("\tData: 0x%h, DUTout_data: 0x%h, REFout_data: 0x%h, DUTout_mask: %b, REFout_mask: %b", data_from_reg, DUTout_data, REFout_data, DUTout_mask, REFout_mask);
        end
    endtask


    // This is where the modules being tested are instantiated. 
    PartialStore DUT(
        .funct(funct),
        .bottom_two(bottom_two),
        .data_from_reg(data_from_reg),
        .we(we),
        .data_to_mem(DUTout_data),
        .mem_write_mask(DUTout_mask));


    /////////////////////////////////////////////////////////////////
    // Change this number to reflect the number of testcases in your
    // testvector input file, which you can find with the command:
    // % wc -l ../sim/tests/testvectors.input
    // //////////////////////////////////////////////////////////////
    localparam testcases = 80;

    reg [73:0] testvector [0:testcases-1]; // Each testcase has 68 bits:
    // 3 for funct 3, 2 for bottom two bits of mem addr, 32 for data from mem, and 32 for output
    integer i; // integer used for looping in non-generate statement

    initial 
    begin
        $vcdpluson;
        $readmemb("../../tests/partialstoretestv.input", testvector);
        for (i = 0; i < testcases; i = i + 1) 
        begin
            // TODO
            #1;
            funct = testvector[i][73:71];
            bottom_two = testvector[i][70:69];
            we = testvector[i][68];
            data_from_reg = testvector[i][67:36];
            REFout_mask = testvector[i][35:32];
            REFout_data = testvector[i][31:0];
            #1;
            checkOutput(funct, bottom_two, data_from_reg, we);
        end
        $display("\n\nALL TESTS PASSED!");
        $vcdplusoff;
        $finish();
    end

endmodule

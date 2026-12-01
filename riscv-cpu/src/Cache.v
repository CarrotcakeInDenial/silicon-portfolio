`include "util.vh"
`include "const.vh"

module cache #
(
  parameter LINES = 64,
  parameter LINE_WIDTH = 512,
  parameter TAG_BITS = `CPU_ADDR_BITS-`ceilLog2(LINES)-`ceilLog2(LINE_WIDTH/8),
  parameter INDEX_BITS = `ceilLog2(LINES),
  parameter OFFSET_BITS = `ceilLog2(LINE_WIDTH/8)-`ceilLog2(`CPU_INST_BITS/8),
  parameter CPU_WIDTH= `CPU_INST_BITS,
  parameter WORD_ADDR_BITS = `CPU_ADDR_BITS-`ceilLog2(`CPU_INST_BITS/8)
)
(
  input clk,
  input reset,

  input                       cpu_req_valid, 
  output                      cpu_req_ready, 
  input [WORD_ADDR_BITS-1:0]  cpu_req_addr,  
  input [CPU_WIDTH-1:0]       cpu_req_data, 
  input [3:0]                 cpu_req_write, 

  output                      cpu_resp_valid, 
  output [CPU_WIDTH-1:0]      cpu_resp_data, 

  output                      mem_req_valid, 
  input                       mem_req_ready, 
  output [WORD_ADDR_BITS-1:`ceilLog2(`MEM_DATA_BITS/CPU_WIDTH)] mem_req_addr, 
  output                           mem_req_rw, 
  output                           mem_req_data_valid,  
  input                            mem_req_data_ready, 
  output [`MEM_DATA_BITS-1:0]      mem_req_data_bits, 
  // byte level masking
  output [(`MEM_DATA_BITS/8)-1:0]  mem_req_data_mask, 

  input                       mem_resp_valid,
  input [`MEM_DATA_BITS-1:0]  mem_resp_data
);

    //STATE MACHINE
    localparam IDLE = 2'd0;
    localparam CACHE = 2'd1;
    localparam READ_MEM = 2'd2;
    localparam WRITE_MEM = 2'd3;

    reg [1:0] state, next_state;
    reg [31:0] cache_req_data, next_cache_req_data;
    reg [3:0] cache_req_write, next_cache_req_write;
    reg cache_req_ready, next_cache_req_ready;
    reg [29:0] cache_req_addr, next_cache_req_addr;
    reg cache_resp_valid;

    wire cache_write, cache_read;

    assign cpu_req_ready = cache_req_ready;
    assign cache_read = (cache_req_write == 4'h0);
    assign cache_write = !cache_read;

    reg [2:0] mem_access_count, next_mem_access_count;

    wire mem_access_done;    
    assign mem_access_done = mem_access_count >= 3'd4;
    //ADDRESS

    wire [5:0] index;
    wire [3:0] offset; // accounts for word allignment
    wire [19:0] tag;

    assign offset = cache_req_addr[3:0];
    assign index = cache_req_addr[9:4];
    assign tag = cache_req_addr[29: 10];

     //DATA Cache
    reg [3:0] cache_we;
    reg [7:0] cache_addr;
    reg [3:0] cache_wmask;
    reg [31:0] din [3:0];
    wire [31:0] dout [3:0];
    wire [1:0] sramnum;

    assign cpu_resp_data = offset[1] ? (offset[0] ? dout[3] : dout[2]) : (offset[0] ? dout[1] : dout[0]);
    assign cpu_resp_valid = cache_resp_valid;
    assign sramnum = offset[1:0];

    //METADATA
    reg meta_we;
    reg [3:0] meta_wmask;
    reg [31:0] metadin;
    reg [5:0] meta_addr; 
    wire [31:0] metadout;    

    wire [TAG_BITS-1:0] cache_tag;
    wire line_valid, line_modified;
    wire tag_match;
    wire cache_hit;    

    assign cache_tag = metadout[19:0];
    assign line_valid = metadout[24];
    assign line_modified = line_valid && metadout[25];
    assign tag_match = (tag == cache_tag);
    assign cache_hit = tag_match && line_valid;   
    
    //MEM 
    reg [31:0] mem_input_read_addr, next_mem_input_read_addr; 
    reg [31:0] mem_input_write_addr, next_mem_input_write_addr;
    reg mem_input_valid, mem_input_data_valid;
    reg mem_input_rw;

    assign mem_req_valid = mem_input_valid;
    assign mem_req_data_valid = mem_input_data_valid;
    assign mem_req_rw = mem_input_rw;
    assign mem_req_data_bits = {dout[3][31:0], dout[2][31:0], dout[1][31:0], dout[0][31:0]};
    assign mem_req_data_mask = 16'hffff;
    assign mem_req_addr = mem_input_rw ? mem_input_write_addr[31:4] : mem_input_read_addr[31:4];

    always @(*) begin
        case (state) 
            IDLE: begin
                next_cache_req_ready = 1'b1;
                mem_input_valid = 1'b0;
                mem_input_data_valid = 1'b0;
                meta_addr = cpu_req_addr[9:4];
                meta_we = 1'b0;
                meta_wmask = 4'b0000;
                if (cpu_req_valid) begin
                    cache_addr = cpu_req_addr[9:2];
                    cache_we = 4'b0000;                    
                    next_cache_req_ready = 1'b0;
                    next_cache_req_addr = cpu_req_addr;
                    next_cache_req_data = cpu_req_data;
                    next_cache_req_write = cpu_req_write;
                    next_mem_input_read_addr = {cpu_req_addr[29:4], 6'b000000};
                    next_state = CACHE;
                end 
                else begin 
                    next_state = IDLE;
                end
            end
            CACHE: begin 
                next_cache_req_ready = 1'b0;
                mem_input_rw = 1'b0;
                mem_input_valid = 1'b0;
                cache_addr = cache_req_addr[9:2];
                cache_we = 4'b0000;
                meta_addr = cache_req_addr[9:4];
                meta_we = 1'b0;
                meta_wmask = 4'b0000;
                next_state = CACHE;
                next_mem_input_read_addr = mem_input_read_addr;
                if (cache_hit && cache_read) begin
                    cache_resp_valid = 1'b1;
                    cache_addr = cache_req_addr[9:2];
                    cache_we = 1'b0;
                    next_cache_req_ready = 1'b1;
                    meta_addr = index;
                    meta_we = 1'b0;
                    meta_wmask = 4'b0000;
                    next_state = IDLE;
                end
                if (cache_hit && cache_write) begin
                    cache_resp_valid = 1'b1;
                    meta_addr = index;
                    meta_we = 1'b1;
                    meta_wmask = 4'b1000;
                    metadin = {8'b00000011, metadout[23:0]};
                    cache_addr = cache_req_addr[9:2];
                    cache_we = 4'b0001 << sramnum;
                    din[sramnum] = cache_req_data;
                    cache_wmask = cache_req_write;
                    next_cache_req_ready = 1'b1;
                    next_state = IDLE;
                end                
                if (!cache_hit && line_modified) begin
                    mem_input_valid = 1'b0; 
                    mem_input_data_valid = 1'b0;
                    mem_input_rw = 1'b0;
                    cache_addr = {index, 2'b00}; 
                    cache_we = 4'b0000;
                    cache_wmask = 4'b1111;
                    next_mem_access_count = 3'd0;
                    next_mem_input_write_addr = {metadout[19:0], index, 6'b000000};                 
                    next_state = WRITE_MEM;
                end
                if (!cache_hit && !line_modified) begin
                    mem_input_valid = 1'b1;
                    if (mem_req_ready) begin
                        mem_input_rw = 1'b0;
                        next_mem_access_count = 3'd0;
                        next_mem_input_read_addr = mem_input_read_addr + 32'd16;
                        next_state = READ_MEM;
                    end 
                end
            end
            READ_MEM: begin
                next_cache_req_ready = 1'b0;
                if (mem_access_done) begin
                    mem_input_valid = 1'b0;
                    meta_addr = index;
                    meta_we = 1'b1;
                    meta_wmask = 4'b1111;
                    metadin = cache_write ? {8'b00000011, 4'b0000, tag} : {8'b00000001, 4'b0000, tag};
                    cache_addr = cache_req_addr[9:2];
                    cache_we = cache_write ? (4'b0001 << sramnum) : 4'b0000;
                    din[sramnum] = cache_req_data;
                    cache_wmask = cache_req_write;
                    next_cache_req_ready = 1'b1;
                    next_state = IDLE;
                end
                else if (mem_resp_valid && !mem_access_done) begin
                    din[0] = mem_resp_data[31:0];
                    din[1] = mem_resp_data[63:32];
                    din[2] = mem_resp_data[95:64];
                    din[3] = mem_resp_data[127:96];
                    cache_addr = {cache_req_addr[9:4], mem_access_count[1:0]};
                    cache_we = 4'b1111;
                    cache_wmask = 4'b1111;
                    mem_input_rw = 1'b0;
                    mem_input_valid = (mem_access_count == 3'd3) ? 1'b0: 1'b1;
                    next_mem_access_count = mem_access_count + 3'd1;
                    next_mem_input_read_addr = mem_input_read_addr + 32'd16;
                    next_state = READ_MEM;
                end
                else begin 
                    next_state = READ_MEM;
                    next_mem_access_count = mem_access_count;
                    next_mem_input_read_addr = mem_input_read_addr;
                end
            end
            WRITE_MEM: begin
                next_cache_req_ready = 1'b0;
                mem_input_rw = 1'b1;
                mem_input_data_valid = 1'b1;
                cache_addr = {index, mem_access_count[1:0]}; // MIGHT work
                cache_we = 4'b0000;    
                cache_wmask = 4'b1111;  
                next_state = WRITE_MEM;
                next_mem_access_count = mem_access_count;
                next_mem_input_write_addr = mem_input_write_addr;
                if (mem_access_done) begin
                    mem_input_valid = 1'b1;
                    if (mem_req_ready) begin 
                        mem_input_data_valid = 1'b0;
                        mem_input_rw = 1'b0;
                        next_mem_access_count = 3'd0;
                        next_mem_input_read_addr = mem_input_read_addr + 32'd16;
                        next_state = READ_MEM;                    
                    end
                end 
                else if (!mem_req_ready && mem_req_data_ready) begin
                    mem_input_data_valid = 1'b1;
                    next_mem_access_count = mem_access_count + 3'd1;
                    next_mem_input_write_addr = mem_input_write_addr + 32'd16;     
                    next_state = WRITE_MEM;                      
                end
                else if (mem_req_ready && !mem_req_data_ready) begin
                    mem_input_valid = 1'b1;
                    mem_input_rw = 1'b1; 
                    cache_addr = {index, mem_access_count[1:0]}; // MIGHT work
                    cache_we = 4'b0000;    
                    cache_wmask = 4'b1111;    
                    next_mem_input_write_addr = mem_input_write_addr;
                    next_state = WRITE_MEM;            
                end 
                else begin
                    next_state = WRITE_MEM;
                    next_mem_access_count = mem_access_count;
                    next_mem_input_write_addr = mem_input_write_addr;
                end
            end 
        endcase
    end 

    always @(posedge clk) begin 
        if (reset) begin
            state <= IDLE;
            cache_req_ready <= 1'b1;
            cache_req_addr <= 30'd0;
            cache_req_data <= 32'd0;
            cache_req_write <= 4'b0000;
            mem_input_read_addr <= 32'd0;
            mem_input_write_addr <= 32'd0;
            mem_access_count <= 3'd0;
        end
        else begin
            state <= next_state; 
            cache_req_ready <= next_cache_req_ready;
            cache_req_addr <= next_cache_req_addr;
            cache_req_data <= next_cache_req_data;
            cache_req_write <= next_cache_req_write;
            mem_input_read_addr <= next_mem_input_read_addr;
            mem_input_write_addr <= next_mem_input_write_addr;
            mem_access_count <= next_mem_access_count;
        end
    end

sram22_64x32m4w8 metadata (
  .clk(clk),
  .we(meta_we),
  .wmask(meta_wmask),
  .addr(meta_addr),
  .din(metadin),
  .dout(metadout)
);

sram22_256x32m4w8 data0 (
  .clk(clk),
  .we(cache_we[0]),
  .wmask(cache_wmask),
  .addr(cache_addr),
  .din(din[0]),
  .dout(dout[0])
); 

sram22_256x32m4w8 data1 (
  .clk(clk),
  .we(cache_we[1]),
  .wmask(cache_wmask),
  .addr(cache_addr),
  .din(din[1]),
  .dout(dout[1])
); 

sram22_256x32m4w8 data2 (
  .clk(clk),
  .we(cache_we[2]),
  .wmask(cache_wmask),
  .addr(cache_addr),
  .din(din[2]),
  .dout(dout[2])
); 

sram22_256x32m4w8 data3 (
  .clk(clk),
  .we(cache_we[3]),
  .wmask(cache_wmask),
  .addr(cache_addr),
  .din(din[3]),
  .dout(dout[3])
); 

endmodule

module tb_scrambler_top;

    reg         clk;
    reg         rst;
    reg         Tx_phy_block_valid;
    reg         Data_stream_en;
    reg         Upstream_Downstream;
    reg  [2:0]  Spg;
    reg  [1:0]  link_id;
    reg  [7:0]  data_in;

    wire [7:0]   data_out_final;
    wire [7:0]   upstream_s0_debug;
    wire [183:0] upstream_state_debug;
    wire [183:0] dnstream_state_debug;

    // Instantiation mapping
    scrambler_top sut (
        .clk                 (clk),
        .rst                 (rst),
        .Tx_phy_block_valid  (Tx_phy_block_valid),
        .Data_stream_en      (Data_stream_en),
        .Upstream_Downstream (Upstream_Downstream),
        .Spg                 (Spg),
        .link_id             (link_id),
        .data_in             (data_in),
        .data_out_final      (data_out_final),
        .upstream_s0_debug   (upstream_s0_debug),
        .upstream_state_debug(upstream_state_debug),
        .dnstream_state_debug(dnstream_state_debug)
    );

    // Clock Generator matching your #5 delay trace
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_scrambler_top);

        rst                 = 1;
        Tx_phy_block_valid  = 0;
        Data_stream_en      = 0;
        Upstream_Downstream = 0;
        Spg                 = 3'd0;
        link_id             = 2'd1; 
        data_in             = 8'h00;

        #40;
        rst = 0;
        #10;
        
        $display("=== Starting Scrambler Framework Verification ===");

        // ---------------------------------------------------------------------
        // CASE 1: Upstream Run Phase
        // ---------------------------------------------------------------------
        $display("\n[MODE] Switch to Upstream Processing");
        Upstream_Downstream = 1; 
        Tx_phy_block_valid  = 1;
        Data_stream_en      = 1;
        
        data_in = 8'hAA; 
        #10; // Wait 1 cycle for data to process through combinational path / clock edge
        $display("Time: %0t ns | Input: 8'h%h (%b) | Scrambled Output: 8'h%h (%b) | LFSR Mask: %b", 
                 $time, data_in, data_in, data_out_final, data_out_final, upstream_s0_debug);
        
        data_in = 8'hBB; 
        #10;
        $display("Time: %0t ns | Input: 8'h%h (%b) | Scrambled Output: 8'h%h (%b) | LFSR Mask: %b", 
                 $time, data_in, data_in, data_out_final, data_out_final, upstream_s0_debug);
        
        // ---------------------------------------------------------------------
        // CASE 2: Downstream Run Phase @ Speed Grade 1
        // ---------------------------------------------------------------------
        $display("\n[MODE] Switch to Downstream Processing @ Speed Grade 1");
        Upstream_Downstream = 0; 
        Spg                 = 3'd1; 
        
        data_in = 8'h11; #10;
        $display("Time: %0t ns | Input: 8'h%h | Scrambled Output: 8'h%h", $time, data_in, data_out_final);
        
        data_in = 8'h22; #10;
        $display("Time: %0t ns | Input: 8'h%h | Scrambled Output: 8'h%h", $time, data_in, data_out_final);

        // ---------------------------------------------------------------------
        // CASE 3: Downstream Run Phase @ Speed Grade 5
        // ---------------------------------------------------------------------
        $display("\n[MODE] Switch to Downstream Processing @ Speed Grade 5");
        Spg                 = 3'd5; 
        
        data_in = 8'h55; #10;
        $display("Time: %0t ns | Input: 8'h%h | Scrambled Output: 8'h%h", $time, data_in, data_out_final);
        
        data_in = 8'h66; #10;
        $display("Time: %0t ns | Input: 8'h%h | Scrambled Output: 8'h%h", $time, data_in, data_out_final);

        $display("\n=== Verification Complete ===");
        $finish;
    end
      
endmodule

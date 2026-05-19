import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_pkg::*;
import FIFO_test_pkg::*;

module top();

    bit clk;

    initial begin
        forever begin
            #1 clk = ~clk;
        end
    end
    
    FIFO_if FIFOif (clk);
    FIFO 
    #(
        .FIFO_WIDTH (FIFO_WIDTH ),
        .FIFO_DEPTH (FIFO_DEPTH )
    )
    DUT(
        .fifoIF (FIFOif )
    );

    bind FIFO FIFO_sva SVA (FIFOif.MON);
    
    

    initial begin
        uvm_config_db#(virtual FIFO_if)::set(null,"uvm_test_top","FIFO_IF",FIFOif);
        run_test("FIFO_test");
    end
    
endmodule
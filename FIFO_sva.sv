import FIFO_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"

module FIFO_sva(FIFO_if.MON fifoIF);

//! report task (wrapper of `uvm_error) so it allowed for assert final -work around-
task sva_error(string msg);
    `uvm_error("FIFO_SVA", msg);
endtask

//! comp assert
always_comb begin
    if(fifoIF.rst_n == 0)begin
        //? outputs
        assert_data_out: assert final(!fifoIF.data_out)
        else sva_error($sformatf("assert_data_out is failing,\n\t\t current value=%0h", fifoIF.data_out));

        assert_wr_ack: assert final(!fifoIF.wr_ack)
        else sva_error($sformatf("assert_wr_ack is failing,\n\t\t current value=%0h", fifoIF.wr_ack));

        assert_overflow: assert final(!fifoIF.overflow)
        else sva_error($sformatf("assert_overflow is failing,\n\t\t current value=%0h", fifoIF.overflow));

        assert_full: assert final(!fifoIF.full)
        else sva_error($sformatf("assert_full is failing,\n\t\t current value=%0h", fifoIF.full));

        assert_empty: assert final(fifoIF.empty)
        else sva_error($sformatf("assert_empty is failing,\n\t\t current value=%0h", fifoIF.empty));

        assert_almostfull: assert final(!fifoIF.almostfull)
        else sva_error($sformatf("assert_almostfull is failing,\n\t\t current value=%0h", fifoIF.almostfull));

        assert_almostempty: assert final(!fifoIF.almostempty)
        else sva_error($sformatf("assert_almostempty is failing,\n\t\t current value=%0h", fifoIF.almostempty));

        assert_underflow: assert final(!fifoIF.underflow)
        else sva_error($sformatf("assert_underflow is failing,\n\t\t current value=%0h", fifoIF.underflow));
    end
end

property ack_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.wr_en & !fifoIF.full) |=> (fifoIF.wr_ack);
endproperty

assert property (ack_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("ack_Assert is failing,\n\t\t current value wr_ack=%0b",fifoIF.wr_ack));

cover property (ack_Assert);

property overFLow_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.wr_en & fifoIF.full) |=> (fifoIF.overflow);
endproperty

assert property (overFLow_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("overFLow_Assert is failing,\n\t\t current value overflow=%0b",fifoIF.overflow));

cover property (overFLow_Assert);

property underFLow_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.rd_en & fifoIF.empty) |=> (fifoIF.underflow);
endproperty

assert property (underFLow_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("underFLow_Assert is failing,\n\t\t current value underflow=%0b",fifoIF.underflow));

cover property (underFLow_Assert);

property empty_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.almostempty && fifoIF.rd_en && !fifoIF.wr_en) |=> (fifoIF.empty);
endproperty

assert property (empty_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("empty_Assert is failing,\n\t\t current value empty=%0b",fifoIF.empty));

cover property (empty_Assert);

property full_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.almostfull && fifoIF.wr_en && !fifoIF.rd_en) |=> (fifoIF.full);
endproperty

assert property (full_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("full_Assert is failing,\n\t\t current value full=%0b",fifoIF.full));

cover property (full_Assert);

property almostempty_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.empty && fifoIF.wr_en) |=> (fifoIF.almostempty);
endproperty

assert property (almostempty_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("almostempty_Assert is failing,\n\t\t current value almostempty=%0b",fifoIF.almostempty));

cover property (almostempty_Assert);

property almostfull_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.full && fifoIF.rd_en) |=> (fifoIF.almostfull);
endproperty

assert property (almostfull_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("almostfull_Assert is failing,\n\t\t current value almostfull=%0b",fifoIF.almostfull));

cover property (almostfull_Assert);
    
property flags_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    ($countones({fifoIF.full,fifoIF.almostfull,fifoIF.empty,fifoIF.almostempty}) == 1 || $countones({fifoIF.full,fifoIF.almostfull,fifoIF.empty,fifoIF.almostempty}) == 0);
endproperty

assert property (flags_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("flags_now_Assert is failing,\n\t\t current values full=%0b , almostfull=%0b , empty=%0b , almostempty=%0b", fifoIF.full , fifoIF.almostfull , fifoIF.empty , fifoIF.almostempty));

cover property (flags_now_Assert);

property uf_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.underflow) |-> ((fifoIF.empty || fifoIF.almostempty) && $past(fifoIF.rd_en));
endproperty

assert property (uf_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("uf_now_Assert is failing,\n\t\t current value underflow=%0b",fifoIF.underflow));

cover property (uf_now_Assert);

property of_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.overflow) |-> ((fifoIF.full || fifoIF.almostfull) && $past(fifoIF.wr_en));
endproperty

assert property (of_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("of_now_Assert is failing,\n\t\t current value overflow=%0b",fifoIF.overflow));

cover property (of_now_Assert);

property ack_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.wr_ack) |-> (!fifoIF.overflow && $past(fifoIF.wr_en));
endproperty

assert property (ack_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("ack_now_Assert is failing,\n\t\t current value wr_ack=%0b",fifoIF.wr_ack));

cover property (ack_now_Assert);

property full_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.full) |-> ($past(fifoIF.full) || $past(fifoIF.almostfull && fifoIF.wr_en && !fifoIF.rd_en));
endproperty

assert property (full_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("full_now_Assert is failing,\n\t\t current value full=%0b",fifoIF.full));

cover property (full_now_Assert);

property empty_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.empty) |-> ($past(fifoIF.empty) || $past(fifoIF.almostempty && fifoIF.rd_en && !fifoIF.wr_en));
endproperty

assert property (empty_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("empty_now_Assert is failing,\n\t\t current value empty=%0b",fifoIF.empty));

cover property (empty_now_Assert);

property almostfull_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.almostfull) |-> ($past(fifoIF.almostfull) || $past(fifoIF.full && fifoIF.rd_en) || $past(!fifoIF.full && fifoIF.wr_en && !fifoIF.rd_en));
endproperty

assert property (almostfull_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("almostfull_now_Assert is failing,\n\t\t current value almostfull=%0b",fifoIF.almostfull));

cover property (almostfull_now_Assert);

property almostempty_now_Assert;
    @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
    (fifoIF.almostempty) |-> ($past(fifoIF.almostempty) || $past(fifoIF.empty && fifoIF.wr_en) || $past(!fifoIF.empty && !fifoIF.wr_en && fifoIF.rd_en));
endproperty

assert property (almostempty_now_Assert)
    else `uvm_error("FIFO_SVA", $sformatf("almostempty_now_Assert is failing,\n\t\t current value almostempty=%0b",fifoIF.almostempty));

cover property (almostempty_now_Assert);

endmodule
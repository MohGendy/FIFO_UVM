////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_if.DUT fifoIF);
parameter FIFO_WIDTH = 16;
parameter FIFO_DEPTH = 8;
// input [FIFO_WIDTH-1:0] fifoIF.data_in;
// input fifoIF.clk, fifoIF.rst_n, fifoIF.wr_en, fifoIF.rd_en;
// output reg [FIFO_WIDTH-1:0] fifoIF.data_out;
// output reg fifoIF.wr_ack, fifoIF.overflow;
// output fifoIF.full, fifoIF.empty, fifoIF.almostfull, fifoIF.almostempty, fifoIF.underflow;
 
localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge fifoIF.clk or negedge fifoIF.rst_n) begin
	if (!fifoIF.rst_n) begin
		wr_ptr <= 0;
        fifoIF.wr_ack <= 0; 
        fifoIF.overflow <= 0;
	end
	else if (fifoIF.wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= fifoIF.data_in;
		fifoIF.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
        fifoIF.overflow <= 0;
	end
	else begin 
		fifoIF.wr_ack <= 0; 
		if (fifoIF.full && fifoIF.wr_en)
			fifoIF.overflow <= 1;
		else
			fifoIF.overflow <= 0;
	end
end

always @(posedge fifoIF.clk or negedge fifoIF.rst_n) begin
    if (!fifoIF.rst_n) begin
        rd_ptr <= 0;
        fifoIF.data_out <= 0;
        fifoIF.underflow <= 0;
	end
	else if (fifoIF.rd_en && count != 0) begin
        fifoIF.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
        fifoIF.underflow <= 0;
	end
    else begin 
        if (fifoIF.empty && fifoIF.rd_en)
            fifoIF.underflow <= 1;
        else
            fifoIF.underflow <= 0;
    end
end

always @(posedge fifoIF.clk or negedge fifoIF.rst_n) begin
	if (!fifoIF.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({fifoIF.wr_en, fifoIF.rd_en} == 2'b10) && !fifoIF.full) 
			count <= count + 1;
		else if ( ({fifoIF.wr_en, fifoIF.rd_en} == 2'b01) && !fifoIF.empty)
			count <= count - 1;
        else if ( ({fifoIF.wr_en, fifoIF.rd_en} == 2'b11) && fifoIF.full)
			count <= count - 1;
        else if ( ({fifoIF.wr_en, fifoIF.rd_en} == 2'b11) && fifoIF.empty)
			count <= count + 1;
	end
end

assign fifoIF.full = (count == FIFO_DEPTH)? 1 : 0;
assign fifoIF.empty = (count == 0)? 1 : 0;
assign fifoIF.almostfull = (count == FIFO_DEPTH-1)? 1 : 0; 
assign fifoIF.almostempty = (count == 1)? 1 : 0;

`ifdef SIM

    //! comp assert
    always_comb begin
        if(fifoIF.rst_n == 0)begin
            //? outputs
            assert_data_out:    assert final(!fifoIF.data_out) else $display("at %0t assert_data_out is failing,\n\t\t current value is %0h",$time,fifoIF.data_out);
            assert_wr_ack:      assert final(!fifoIF.wr_ack) else $display("at %0t assert_wr_ack is failing,\n\t\t current value is %0h",$time,fifoIF.wr_ack);
            assert_overflow:    assert final(!fifoIF.overflow) else $display("at %0t assert_overflow is failing,\n\t\t current value is %0h",$time,fifoIF.overflow);
            assert_full:        assert final(!fifoIF.full) else $display("at %0t assert_full is failing,\n\t\t current value is %0h",$time,fifoIF.full);
            assert_empty:       assert final(fifoIF.empty) else $display("at %0t assert_empty is failing,\n\t\t current value is %0h",$time,fifoIF.empty);
            assert_almostfull:  assert final(!fifoIF.almostfull) else $display("at %0t assert_almostfull is failing,\n\t\t current value is %0h",$time,fifoIF.almostfull);
            assert_almostempty: assert final(!fifoIF.almostempty) else $display("at %0t assert_almostempty is failing,\n\t\t current value is %0h",$time,fifoIF.almostempty);
            assert_underflow:   assert final(!fifoIF.underflow) else $display("at %0t assert_underflow is failing,\n\t\t current value is %0h",$time,fifoIF.underflow);
    
            //? internal signal
            assert_wr_ptr:      assert final(!wr_ptr) else $display("at %0t assert_wr_ptr is failing,\n\t\t current value is %0h",$time,wr_ptr);
            assert_rd_ptr:      assert final(!rd_ptr) else $display("at %0t assert_rd_ptr is failing,\n\t\t current value is %0h",$time,rd_ptr);
            assert_count:       assert final(!count) else $display("at %0t assert_count is failing,\n\t\t current value is %0h",$time,count);

        end
    end

    property ack_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (fifoIF.wr_en & !fifoIF.full) |=> (fifoIF.wr_ack);
    endproperty

    assert property (ack_Assert)
        else $display("at %0t ack_Assert is failing,\n\t\t current value wr_ack=%0b",$time,fifoIF.wr_ack);

    cover property (ack_Assert);

    property overFLow_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (fifoIF.wr_en & fifoIF.full) |=> (fifoIF.overflow);
    endproperty

    assert property (overFLow_Assert)
        else $display("at %0t overFLow_Assert is failing,\n\t\t current value overflow=%0b",$time,fifoIF.overflow);

    cover property (overFLow_Assert);

    property underFLow_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (fifoIF.rd_en & fifoIF.empty) |=> (fifoIF.underflow);
    endproperty

    assert property (underFLow_Assert)
        else $display("at %0t underFLow_Assert is failing,\n\t\t current value underflow=%0b",$time,fifoIF.underflow);

    cover property (underFLow_Assert);

    property empty_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (count == 0) |-> (fifoIF.empty);
    endproperty

    assert property (empty_Assert)
        else $display("at %0t empty_Assert is failing,\n\t\t current value empty=%0b",$time,fifoIF.empty);

    cover property (empty_Assert);

    property full_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (count == FIFO_DEPTH) |-> (fifoIF.full);
    endproperty

    assert property (full_Assert)
        else $display("at %0t full_Assert is failing,\n\t\t current value full=%0b",$time,fifoIF.full);

    cover property (full_Assert);

    property almostempty_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (count == 1) |-> (fifoIF.almostempty);
    endproperty

    assert property (almostempty_Assert)
        else $display("at %0t almostempty_Assert is failing,\n\t\t current value almostempty=%0b",$time,fifoIF.almostempty);

    cover property (almostempty_Assert);

    property almostfull_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (count == FIFO_DEPTH - 1) |-> (fifoIF.almostfull);
    endproperty

    assert property (almostfull_Assert)
        else $display("at %0t almostfull_Assert is failing,\n\t\t current value almostfull=%0b",$time,fifoIF.almostfull);

    cover property (almostfull_Assert);

    property wr_ptr_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (wr_ptr == FIFO_DEPTH - 1 && fifoIF.wr_en && !fifoIF.full ) |=> (wr_ptr == 0);
    endproperty

    assert property (wr_ptr_Assert)
        else $display("at %0t wr_ptr_Assert is failing,\n\t\t current value wr_ptr=%0d",$time,wr_ptr);

    cover property (wr_ptr_Assert);

    property rd_ptr_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (rd_ptr == FIFO_DEPTH - 1 && fifoIF.rd_en && !fifoIF.empty ) |=> (rd_ptr == 0);
    endproperty

    assert property (rd_ptr_Assert)
        else $display("at %0t rd_ptr_Assert is failing,\n\t\t current value rd_ptr=%0d",$time,rd_ptr);

    cover property (rd_ptr_Assert);

    property wr_ptr_th_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (wr_ptr < FIFO_DEPTH);
    endproperty

    assert property (wr_ptr_th_Assert)
        else $display("at %0t wr_ptr_th_Assert is failing,\n\t\t current value wr_ptr=%0d",$time,wr_ptr);

    cover property (wr_ptr_th_Assert);

    property rd_ptr_th_Assert;
      @(posedge fifoIF.clk) disable iff (!fifoIF.rst_n) 
        (rd_ptr < FIFO_DEPTH);
    endproperty

    assert property (rd_ptr_th_Assert)
        else $display("at %0t rd_ptr_th_Assert is failing,\n\t\t current value rd_ptr=%0d",$time,rd_ptr);

    cover property (rd_ptr_th_Assert);

`endif

endmodule
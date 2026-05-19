package FIFO_sequence_pkg;
import FIFO_seq_item_pkg::*;
import FIFO_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"

class FIFO_reset_sequence extends uvm_sequence;
    `uvm_object_utils(FIFO_reset_sequence)
    FIFO_seq_item seq_item;

    function new(string name = "FIFO_reset_sequence");
        super.new(name);
    endfunction

    task body;
        seq_item = FIFO_seq_item::type_id::create("seq_item");
        start_item(seq_item);
        seq_item.rst_n = 0;
        seq_item.data_in = 0;
        seq_item.wr_en = 0;
        seq_item.rd_en = 0;
        finish_item(seq_item);
    endtask

endclass

class FIFO_rd_sequence extends uvm_sequence;
    `uvm_object_utils(FIFO_rd_sequence)
    FIFO_seq_item seq_item;

    function new(string name = "FIFO_rd_sequence");
        super.new(name);
    endfunction

    task body;
        seq_item = FIFO_seq_item::type_id::create("seq_item");
        seq_item.WR_EN_ON_DIST = 0;
        seq_item.RD_EN_ON_DIST = 50;
        repeat(40) begin
            start_item(seq_item);
            assert(seq_item.randomize());
            finish_item(seq_item);
        end
    endtask

endclass

class FIFO_wr_sequence extends uvm_sequence;
    `uvm_object_utils(FIFO_wr_sequence)
    FIFO_seq_item seq_item;

    function new(string name = "FIFO_wr_sequence");
        super.new(name);
    endfunction

    task body;
        seq_item = FIFO_seq_item::type_id::create("seq_item");
        seq_item.WR_EN_ON_DIST = 50;
        seq_item.RD_EN_ON_DIST = 0;
        repeat(40) begin
            start_item(seq_item);
            assert(seq_item.randomize());
            finish_item(seq_item);
        end
    endtask

endclass

class FIFO_main_sequence extends uvm_sequence;
    `uvm_object_utils(FIFO_main_sequence)
    FIFO_seq_item seq_item;

    function new(string name = "FIFO_main_sequence");
        super.new(name);
    endfunction

    task body;
        seq_item = FIFO_seq_item::type_id::create("seq_item");
        repeat(10000) begin
            start_item(seq_item);
            assert(seq_item.randomize());
            finish_item(seq_item);
        end
    endtask

endclass




endpackage
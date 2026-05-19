package FIFO_driver_pkg;
import uvm_pkg::*;
import FIFO_seq_item_pkg::*;
`include "uvm_macros.svh"

class FIFO_driver extends uvm_driver #(FIFO_seq_item);
  `uvm_component_utils(FIFO_driver)

    virtual FIFO_if FIFO_vif;
    FIFO_seq_item seq_item;

  function new(string name = "FIFO_driver", uvm_component parent = null);
    super.new(name,parent);
  endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            seq_item = FIFO_seq_item::type_id::create("seq_item");
            seq_item_port.get_next_item(seq_item);
            FIFO_vif.rst_n = seq_item.rst_n;
            FIFO_vif.data_in = seq_item.data_in;
            FIFO_vif.wr_en = seq_item.wr_en;
            FIFO_vif.rd_en = seq_item.rd_en;        
            @(negedge FIFO_vif.clk);
            seq_item_port.item_done();
            `uvm_info("FIFO_DRIVER", $sformatf("Drinvng stimulus:\n\t\t%s",seq_item.convert2string_stimulas()) , UVM_HIGH)
        end
    endtask



endclass

endpackage


package FIFO_scoreboard_pkg;
import uvm_pkg::*;
import FIFO_seq_item_pkg::*;
import FIFO_pkg::*;
`include "uvm_macros.svh"

class FIFO_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(FIFO_scoreboard)

    
    uvm_analysis_export #(FIFO_seq_item) sb_export;
    uvm_tlm_analysis_fifo #(FIFO_seq_item) sb_fifo;
    FIFO_seq_item seq_item;

    logic [FIFO_WIDTH-1:0] data_out_ref;
    logic wr_ack_ref, overflow_ref;
    logic full_ref, empty_ref, almostfull_ref, almostempty_ref, underflow_ref;

    logic [FIFO_WIDTH-1:0] ref_FIFO [$];

    int correct_count = 0;
    int error_count = 0;

    function new(string name = "FIFO_scoreboard" , uvm_component parent = null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        sb_export = new("sb_export",this);
        sb_fifo = new("sb_fifo",this);        
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        sb_export.connect(sb_fifo.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            sb_fifo.get(seq_item);
            reference_model(seq_item);
            if(
                data_out_ref == seq_item.data_out 
                && wr_ack_ref == seq_item.wr_ack 
                && overflow_ref == seq_item.overflow 
                && full_ref == seq_item.full 
                && empty_ref == seq_item.empty 
                && almostfull_ref == seq_item.almostfull 
                && almostempty_ref == seq_item.almostempty 
                && underflow_ref == seq_item.underflow 
            ) 
                correct_count++;
            else begin
                error_count++;
                `uvm_error("FIFO_SCOREBOARD", 
                $sformatf("INVALID OUTPUT\n\t\tInputs: data_in=%0h WE=%0b RE=%0b rst=%0b\n\t\tREF:    data_out=%0h full=%0b empty=%0b almostfull=%0b almostempty=%0b overflow=%0b underflow=%0b wr_ack=%0b\n\t\tTXN:    data_out=%0h full=%0b empty=%0b almostfull=%0b almostempty=%0b overflow=%0b underflow=%0b wr_ack=%0b",
                    seq_item.data_in, seq_item.wr_en, seq_item.rd_en, seq_item.rst_n,
                    data_out_ref, full_ref, empty_ref, almostfull_ref, almostempty_ref,
                    overflow_ref, underflow_ref, wr_ack_ref,
                    seq_item.data_out, seq_item.full, seq_item.empty, seq_item.almostfull, seq_item.almostempty,
                    seq_item.overflow, seq_item.underflow, seq_item.wr_ack))
            end
        end
    endtask

    function void reference_model(FIFO_seq_item seq_item);
        if(!seq_item.rst_n) begin
            ref_FIFO.delete();
            data_out_ref = 0;
            wr_ack_ref = 0;
            overflow_ref = 0;
            full_ref = 0;
            empty_ref = 1;
            almostfull_ref = 0;
            almostempty_ref = 0;
            underflow_ref = 0;
        end else begin
            // ? seq flags
            overflow_ref = seq_item.wr_en && (ref_FIFO.size() == FIFO_DEPTH);
            underflow_ref = seq_item.rd_en && (ref_FIFO.size() == 0);
            
            if(seq_item.wr_en && !full_ref) begin
                ref_FIFO.push_back(seq_item.data_in);
                wr_ack_ref = 1;
            end else wr_ack_ref = 0;
            if(seq_item.rd_en && !empty_ref) begin
                data_out_ref = ref_FIFO.pop_front();
            end
            
            // ? comp flags
            full_ref = (ref_FIFO.size() == FIFO_DEPTH);
            almostfull_ref = (ref_FIFO.size() == FIFO_DEPTH-1);
            empty_ref = (ref_FIFO.size() == 0);
            almostempty_ref = (ref_FIFO.size() == 1);
        end
        
    endfunction


    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("report_phase", $sformatf("total correct transaction: %0d",correct_count), UVM_LOW);
        `uvm_info("report_phase", $sformatf("total failed transaction : %0d",error_count), UVM_LOW);
    endfunction

endclass
endpackage
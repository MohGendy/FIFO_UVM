package FIFO_coverage_pkg;
import uvm_pkg::*;
import FIFO_seq_item_pkg::*;
import FIFO_pkg::*;
`include "uvm_macros.svh"

class FIFO_coverage extends uvm_component;

    `uvm_component_utils(FIFO_coverage)


    uvm_analysis_export #(FIFO_seq_item) cov_export;
    uvm_tlm_analysis_fifo #(FIFO_seq_item) cov_fifo;
    FIFO_seq_item seq_item;

    covergroup fifo_cg;
        
        //? inputs
        rst_cp: coverpoint seq_item.rst_n {
            bins rst_n_bins[] = {0, 1};
        }
        we_cp: coverpoint seq_item.wr_en {
            bins we_bins[] = {0, 1};
        }
        re_cp: coverpoint seq_item.rd_en{
            bins re_bins[] = {0, 1};
        }

        //? input cross input
        rst_cr_re:  cross rst_cp, re_cp;
        rst_cr_we:  cross rst_cp, we_cp;
        re_cr_we:   cross re_cp, we_cp;

        //? outputs
        of_cp: coverpoint seq_item.overflow {
            bins overflow = {1};
            bins normalflow = {0};
        }
        uf_cp: coverpoint seq_item.underflow {
            bins underflow = {1};
            bins normalflow = {0};
        }

        full_cp: coverpoint seq_item.full {
            bins full = {1};
            bins notfull = {0};
        }
        almostfull_cp: coverpoint seq_item.almostfull {
            bins almostfull = {1};
            bins notalmostfull = {0};
        }

        empty_cp: coverpoint seq_item.empty {
            bins empty = {1};
            bins notempty = {0};
        }
        almostempty_cp: coverpoint seq_item.almostempty {
            bins almostempty = {1};
            bins notalmostempty = {0};
        }
        ack_cp: coverpoint seq_item.wr_ack {
            bins ack = {1};
            bins noack = {0};
        }

        //? output cross output
        of_cr_full: cross of_cp, full_cp, almostfull_cp {
            option.cross_auto_bin_max = 0;
            illegal_bins invalid_all_asserted = binsof(of_cp.overflow) && binsof(full_cp.full) && binsof(almostfull_cp.almostfull); 
            illegal_bins invalid_non_asserted = binsof(of_cp.overflow) && binsof(full_cp.notfull) && binsof(almostfull_cp.notalmostfull); 
        }
        
        uf_cr_empty: cross uf_cp, empty_cp, almostempty_cp {
            option.cross_auto_bin_max = 0;
            illegal_bins invalid_all_asserted = binsof(uf_cp.underflow) && binsof(empty_cp.empty) && binsof(almostempty_cp.almostempty); 
            illegal_bins invalid_non_asserted = binsof(uf_cp.underflow) && binsof(empty_cp.notempty) && binsof(almostempty_cp.notalmostempty); 
        }

        op_cr_op: cross full_cp, empty_cp, almostfull_cp, almostempty_cp {
            //! Legal bins
            bins full_only = binsof(full_cp.full) 
                                && binsof(empty_cp.notempty) 
                                && binsof(almostfull_cp.notalmostfull) 
                                && binsof(almostempty_cp.notalmostempty); // 1000
            bins empty_only = binsof(full_cp.notfull) 
                                && binsof(empty_cp.empty) 
                                && binsof(almostfull_cp.notalmostfull) 
                                && binsof(almostempty_cp.notalmostempty); // 0100
            bins almostfull_only = binsof(full_cp.notfull) 
                                && binsof(empty_cp.notempty) 
                                && binsof(almostfull_cp.almostfull) 
                                && binsof(almostempty_cp.notalmostempty); // 0010
            bins almostempty_only = binsof(full_cp.notfull) 
                                && binsof(empty_cp.notempty) 
                                && binsof(almostfull_cp.notalmostfull) 
                                && binsof(almostempty_cp.almostempty);   // 0001
            bins noFlags = binsof(full_cp.notfull) 
                                && binsof(empty_cp.notempty) 
                                && binsof(almostfull_cp.notalmostfull) 
                                && binsof(almostempty_cp.notalmostempty); // 0000
            //! Illegal bins (all other 11 combinations)
            illegal_bins invalid1  = binsof(full_cp.full) && binsof(empty_cp.empty);
            illegal_bins invalid2  = binsof(full_cp.full) && binsof(almostfull_cp.almostfull);
            illegal_bins invalid3  = binsof(full_cp.full) && binsof(almostempty_cp.almostempty);
            illegal_bins invalid4  = binsof(empty_cp.empty) && binsof(almostfull_cp.almostfull);
            illegal_bins invalid5  = binsof(empty_cp.empty) && binsof(almostempty_cp.almostempty);
            illegal_bins invalid6  = binsof(almostfull_cp.almostfull) && binsof(almostempty_cp.almostempty);
            illegal_bins invalid7  = binsof(full_cp.full) && binsof(empty_cp.empty) && binsof(almostfull_cp.almostfull);
            illegal_bins invalid8  = binsof(full_cp.full) && binsof(empty_cp.empty) && binsof(almostempty_cp.almostempty);
            illegal_bins invalid9  = binsof(full_cp.full) && binsof(almostfull_cp.almostfull) && binsof(almostempty_cp.almostempty);
            illegal_bins invalid10 = binsof(empty_cp.empty) && binsof(almostfull_cp.almostfull) && binsof(almostempty_cp.almostempty);
            illegal_bins invalid11 = binsof(full_cp.full) && binsof(empty_cp.empty) && binsof(almostfull_cp.almostfull) && binsof(almostempty_cp.almostempty);
        }


        //? inputs cross outputs
        we_cr_of: cross we_cp, of_cp {
            illegal_bins invalid = binsof(we_cp) intersect {0} && binsof(of_cp.overflow);
        }
        we_cr_uf: cross we_cp, uf_cp;
        we_cr_full: cross we_cp, full_cp;
        we_cr_almostfull: cross we_cp, almostfull_cp;
        we_cr_empty: cross we_cp, empty_cp;
        we_cr_almostempty: cross we_cp, almostempty_cp;
        we_cr_ack: cross we_cp, ack_cp {
            option.cross_auto_bin_max = 0;
            illegal_bins invalid = binsof(we_cp) intersect {0} && binsof(ack_cp.ack);
            bins acked = binsof(we_cp) intersect {1} && binsof(ack_cp.ack);
        }

        re_cr_of: cross re_cp, of_cp;
        re_cr_uf: cross re_cp, uf_cp {
            illegal_bins invalid = binsof(re_cp) intersect {0} && binsof(uf_cp.underflow);
        }
        re_cr_full: cross re_cp, full_cp {
            illegal_bins invalid = binsof(re_cp) intersect {1} && binsof(full_cp.full);
        }
        re_cr_almostfull: cross re_cp, almostfull_cp;
        re_cr_empty: cross re_cp, empty_cp;
        re_cr_almostempty: cross re_cp, almostempty_cp;
        re_cr_ack: cross re_cp, ack_cp;
        
    endgroup

    function new(string name = "FIFO_scoreboard" , uvm_component parent = null);
        super.new(name,parent);
        fifo_cg = new();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        cov_export = new("cov_export",this);
        cov_fifo = new("cov_fifo",this);        
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        cov_export.connect(cov_fifo.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        forever begin
            cov_fifo.get(seq_item);
            fifo_cg.sample();
        end
    endtask



endclass

endpackage
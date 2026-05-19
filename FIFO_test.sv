package FIFO_test_pkg;
import FIFO_env_pkg::*;
import FIFO_config_pkg::*;
import FIFO_sequence_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"


class FIFO_test extends uvm_test;
    `uvm_component_utils(FIFO_test)

    FIFO_env env;
    FIFO_config FIFO_cfg;
    FIFO_main_sequence main_seq;
    FIFO_reset_sequence reset_seq;
    FIFO_rd_sequence rd_seq;
    FIFO_wr_sequence wr_seq;

    function  new(string name = "FIFO_test", uvm_component parent = null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = FIFO_env::type_id::create("env",this);
        FIFO_cfg = FIFO_config::type_id::create("FIFO_cfg");
        main_seq = FIFO_main_sequence::type_id::create("main_seq");
        reset_seq = FIFO_reset_sequence::type_id::create("reset_seq");
        rd_seq = FIFO_rd_sequence::type_id::create("rd_seq");
        wr_seq = FIFO_wr_sequence::type_id::create("wr_seq");
        
        if (!uvm_config_db#(virtual FIFO_if)::get(this,"","FIFO_IF",FIFO_cfg.FIFO_vif))
            `uvm_fatal("build_phase","unable to get virtual interface");
        
        uvm_config_db#(FIFO_config)::set(null,"*","CFG",FIFO_cfg);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);

        `uvm_info("run_phase", "reset seq started", UVM_LOW);
        reset_seq.start(env.agt.sqr);
        `uvm_info("run_phase", "reset seq ended", UVM_LOW);
        
        `uvm_info("run_phase", "write seq 1st time started", UVM_LOW);
        wr_seq.start(env.agt.sqr);
        `uvm_info("run_phase", "write seq 1st time ended", UVM_LOW);
        
        `uvm_info("run_phase", "read seq 1st time started", UVM_LOW);
        rd_seq.start(env.agt.sqr);
        `uvm_info("run_phase", "read seq 1st time ended", UVM_LOW);
        
        `uvm_info("run_phase", "write seq 2nd time started", UVM_LOW);
        wr_seq.start(env.agt.sqr);
        `uvm_info("run_phase", "write seq 2nd time ended", UVM_LOW);
        
        `uvm_info("run_phase", "read seq 2nd time started", UVM_LOW);
        rd_seq.start(env.agt.sqr);
        `uvm_info("run_phase", "read seq 2nd time ended", UVM_LOW);
        
        `uvm_info("run_phase", "main seq started", UVM_LOW);
        main_seq.start(env.agt.sqr);
        `uvm_info("run_phase", "main seq ended", UVM_LOW);

        phase.drop_objection(this);
    endtask
endclass: FIFO_test
endpackage
package apb_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    typedef enum bit {APB_READ=0, APB_WRITE=1} apb_cmd_e;
    typedef enum {APB_MASTER, APB_SLAVE} apb_agent_role_e;


    `include "apb_packet.sv"
    `include "apb_driver_master.sv"
    `include "apb_driver_slave.sv"
    `include "apb_monitor.sv"
    `include "apb_sequence.sv"
    `include "apb_sequencer.sv"
    `include "apb_agent.sv"
    `include "apb_env.sv"
    `include "apb_test.sv"
endpackage : apb_pkg
class apb_agent extends uvm_agent;

    uvm_active_passive_enum is_active = UVM_ACTIVE;
    apb_agent_role_e role;
    apb_monitor monitor;
    apb_driver_master driver_master;
    apb_driver_slave driver_slave;
    apb_sequencer sequencer;

    `uvm_component_utils_begin(apb_agent)
        `uvm_field_enum(apb_agent_role_e, role, UVM_DEFAULT)
        `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_DEFAULT)
    `uvm_component_utils_end
 

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        monitor = apb_monitor::type_id::create("monitor", this);

        if (!uvm_config_db#(apb_agent_role_e)::get(this, "", "role", role)) begin
            `uvm_warning("APB_AGENT", "role not found in config_db, defaulting to MASTER")
            role = APB_MASTER;
        end

        void'(uvm_config_int::get(this, "", "is_active", is_active));

        if (is_active == UVM_ACTIVE) begin
            sequencer = apb_sequencer::type_id::create("sequencer", this);
            if(role==APB_MASTER)
                driver_master = apb_driver_master::type_id::create("driver_master", this);
            else
                driver_slave = apb_driver_slave::type_id::create("driver_slave", this);
        end
            `uvm_info("APB_AGENT", $sformatf("Created %s agent as %s",
                (is_active == UVM_ACTIVE) ? "ACTIVE" : "PASSIVE",
                (role == APB_MASTER) ? "MASTER" : "SLAVE"), UVM_LOW)
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        
        if (is_active == UVM_ACTIVE) begin
            if(role==APB_MASTER)
                driver_master.seq_item_port.connect(sequencer.seq_item_export);
            else
                driver_slave.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction

endclass
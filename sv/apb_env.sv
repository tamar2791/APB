class apb_env extends uvm_env;
    `uvm_component_utils(apb_env)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    apb_agent master_agent;
    apb_agent slave_agent;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name(), "Building APB environment with master & slave agents", UVM_LOW)

        uvm_config_db#(apb_agent_role_e)::set(this, "master_agent", "role", APB_MASTER);
        uvm_config_db#(apb_agent_role_e)::set(this, "slave_agent", "role", APB_SLAVE);

        master_agent = apb_agent::type_id::create("master_agent", this);
        slave_agent  = apb_agent::type_id::create("slave_agent", this);
    endfunction

endclass
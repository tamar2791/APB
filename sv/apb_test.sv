class apb_test extends uvm_test;
  `uvm_component_utils(apb_test)

  apb_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_env::type_id::create("env", this);
    uvm_config_int::set( this, "*", "recording_detail", 1); 
    `uvm_info(get_type_name(), "Environment created successfully", UVM_LOW)

    uvm_config_wrapper::set(this,
        "env.master_agent.sequencer.run_phase",
        "default_sequence",
        apb_base_seq::get_type());

    `uvm_info(get_type_name(),"Build phase done - default sequence set",UVM_HIGH)
  endfunction

    virtual task run_phase(uvm_phase phase);
        uvm_objection obj = phase.get_objection(); 
        obj.set_drain_time(this, 200ns); 
    endtask

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    virtual function void check_phase(uvm_phase phase);
        check_config_usage();
    endfunction
endclass
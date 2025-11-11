class apb_driver_master extends uvm_driver #(apb_packet);

  `uvm_component_utils(apb_driver_master)

  virtual apb_if.master_drv vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void connect_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual apb_if.master_drv)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for master driver");
  endfunction

  task run_phase(uvm_phase phase);
    apb_packet req;
    forever begin
      seq_item_port.get_next_item(req);
      begin_tr(req, "Driver_Master_APB_Packet");
      drive_to_dut(req);
      seq_item_port.item_done();
      end_tr(req);
    end
  endtask

  task drive_to_dut(apb_packet req);
    // Init signals
    vif.psel    <= 0;
    vif.penable <= 0;
    vif.pwrite  <= 0;
    vif.paddr   <= 0;
    vif.pwdata  <= 0;
    @(posedge vif.pclk);

    // SETUP phase
    vif.paddr   <= req.addr;
    vif.pwdata  <= req.data;
    vif.pwrite  <= (req.cmd == APB_WRITE);
    vif.psel    <= 1;
    vif.penable <= 0;
    @(posedge vif.pclk);

    // ENABLE phase
    vif.penable <= 1;
    wait (vif.pready == 1);

    @(posedge vif.pclk);
    if (req.cmd == APB_READ) begin
      req.data = vif.prdata;
      `uvm_info(get_type_name(),
        $sformatf("Read data 0x%0h from addr 0x%0h", vif.prdata, req.addr),
        UVM_MEDIUM)
    end

    vif.psel    <= 0;
    vif.penable <= 0;
    @(posedge vif.pclk);
  endtask

endclass
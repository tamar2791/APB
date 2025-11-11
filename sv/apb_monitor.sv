class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)

  virtual apb_if.monitor vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void connect_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual apb_if.monitor)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for monitor");
  endfunction

  task run_phase(uvm_phase phase);
    apb_packet pkt;

    // Reset detect
    @(negedge vif.prst_n);
    @(posedge vif.prst_n);
    `uvm_info(get_type_name(), "Detected Reset Done", UVM_LOW);

    // Main monitoring loop
    forever @(posedge vif.pclk) begin
      if (vif.psel && !vif.penable) begin
        pkt = apb_packet::type_id::create("pkt");
        pkt.addr = vif.paddr;
        pkt.cmd  = vif.pwrite ? APB_WRITE : APB_READ;
        pkt.data = vif.pwrite ? vif.pwdata : vif.prdata;

        begin_tr(pkt, "Monitor_APB_Transaction");
        @(posedge vif.penable);
        @(negedge vif.penable);
        end_tr(pkt);

        `uvm_info(get_type_name(),
          $sformatf("MONITOR: addr=0x%0h, cmd=%s, data=0x%0h",
          pkt.addr,
          (pkt.cmd == APB_WRITE) ? "WRITE" : "READ",
          pkt.data),
          UVM_LOW)

      end
    end
  endtask
endclass
class apb_driver_slave extends uvm_driver #(apb_packet);
  `uvm_component_utils(apb_driver_slave)

  virtual apb_if.slave_drv vif;
  bit [31:0] mem[0:255];

  function new(string name, uvm_component parent);
    super.new(name, parent);
    for (int i = 0; i < 256; i++) mem[i] = i;
  endfunction

  function void connect_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual apb_if.slave_drv)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for slave driver");
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      @(posedge vif.pclk);

      if (vif.psel && !vif.penable) begin
        if (vif.pwrite) begin
          // כתיבה
          @(posedge vif.pclk);
          if (vif.penable && vif.pwrite && vif.psel) begin
            mem[vif.paddr[7:0]] <= vif.pwdata;
            vif.pready <= 1;
            `uvm_info(get_type_name(),
              $sformatf("WRITE addr=0x%0h data=0x%0h", vif.paddr, vif.pwdata),
              UVM_LOW)
            wait (!vif.psel);
            vif.pready <= 0;
          end
        end else begin
          // קריאה
          begin_tr()
          vif.prdata <= mem[vif.paddr[7:0]];
          vif.pready <= 1;
          `uvm_info(get_type_name(),
            $sformatf("READ addr=0x%0h -> data=0x%0h", vif.paddr, mem[vif.paddr[7:0]]),
            UVM_LOW)
          wait (!vif.psel);
          vif.pready <= 0;
        end
      end else begin
        vif.pready <= 0;
      end
    end
  endtask
endclass